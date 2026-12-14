use serde::Deserialize;
use std::collections::HashMap;
use std::env;
use std::fs;
use std::io::{self, Read};
use std::path::{Path, PathBuf};
use time::format_description::well_known::Rfc3339;
use time::OffsetDateTime;

#[derive(Default, Deserialize)]
struct Input {
    workspace: Option<Workspace>,
    cwd: Option<String>,
    worktree: Option<Worktree>,
    vcs: Option<Vcs>,
    context_window: Option<ContextWindow>,
    model: Option<Model>,
    quota: Option<HashMap<String, QuotaBucket>>,
}

#[derive(Deserialize)]
struct Worktree {
    name: Option<String>,
}

#[derive(Deserialize)]
struct Workspace {
    current_dir: Option<String>,
    project_dir: Option<String>,
}

#[derive(Deserialize)]
struct Vcs {
    branch: Option<String>,
}

#[derive(Deserialize)]
struct ContextWindow {
    used_percentage: Option<f64>,
    total_input_tokens: Option<f64>,
    total_output_tokens: Option<f64>,
    context_window_size: Option<f64>,
}

#[derive(Deserialize)]
struct Model {
    display_name: Option<String>,
    id: Option<String>,
}

#[derive(Deserialize)]
struct QuotaBucket {
    remaining_fraction: Option<f64>,
    remaining_percentage: Option<f64>,
    remaining_percent: Option<f64>,
    percent: Option<f64>,
    reset_in_seconds: Option<f64>,
    reset_time: Option<String>,
}

fn non_empty(s: Option<&str>) -> Option<&str> {
    s.filter(|v| !v.is_empty())
}

fn basename(path: &str) -> Option<&str> {
    let trimmed = path.trim_end_matches(['/', '\\']);
    if trimmed.is_empty() {
        return None;
    }
    Path::new(trimmed).file_name()?.to_str()
}

struct GitInfo {
    toplevel: Option<String>,
    branch: Option<String>,
    linked_worktree: bool,
}

fn inspect_git(start_path: &Path) -> GitInfo {
    let Ok(mut curr) =
        fs::canonicalize(start_path).or_else(|_| Ok::<PathBuf, io::Error>(start_path.to_path_buf()))
    else {
        return GitInfo {
            toplevel: None,
            branch: None,
            linked_worktree: false,
        };
    };

    loop {
        let git_entry = curr.join(".git");
        if git_entry.exists() {
            let toplevel = curr
                .file_name()
                .and_then(|n| n.to_str())
                .map(str::to_string);

            let (git_dir, linked_worktree) = if git_entry.is_file() {
                let resolved = fs::read_to_string(&git_entry)
                    .ok()
                    .and_then(|content| {
                        let line = content.trim();
                        line.strip_prefix("gitdir:").map(|rest| {
                            let target = Path::new(rest.trim());
                            if target.is_absolute() {
                                target.to_path_buf()
                            } else {
                                curr.join(target)
                            }
                        })
                    })
                    .unwrap_or(git_entry);
                let is_linked = resolved.join("commondir").is_file();
                (resolved, is_linked)
            } else {
                (git_entry, false)
            };

            let branch = fs::read_to_string(git_dir.join("HEAD")).ok().and_then(|h| {
                let head = h.trim();
                if let Some(b) = head.strip_prefix("ref: refs/heads/") {
                    Some(b.to_string())
                } else if !head.is_empty() {
                    Some(head.chars().take(7).collect())
                } else {
                    None
                }
            });

            return GitInfo {
                toplevel,
                branch,
                linked_worktree,
            };
        }

        if !curr.pop() {
            break;
        }
    }

    GitInfo {
        toplevel: None,
        branch: None,
        linked_worktree: false,
    }
}

fn get_quota_pct(bucket: Option<&QuotaBucket>) -> Option<String> {
    let b = bucket?;
    if let Some(rem) = b.remaining_fraction {
        return Some(format!("{}%", (rem * 100.0).round() as i64));
    }
    for val in [b.remaining_percentage, b.remaining_percent, b.percent]
        .into_iter()
        .flatten()
    {
        return Some(format!("{}%", val.round() as i64));
    }
    None
}

fn format_reset_duration(bucket: Option<&QuotaBucket>) -> String {
    let Some(b) = bucket else {
        return "0h 0m".to_string();
    };

    let secs = b.reset_in_seconds.map(|s| s as i64).or_else(|| {
        let s = b.reset_time.as_deref()?;
        let t = OffsetDateTime::parse(s, &Rfc3339).ok()?;
        Some((t - OffsetDateTime::now_utc()).whole_seconds())
    });

    if let Some(secs) = secs {
        let secs = secs.max(0);
        let d = secs / 86400;
        let h = (secs % 86400) / 3600;
        let m = (secs % 3600) / 60;
        return if d > 0 {
            format!("{d}d {h}h")
        } else {
            format!("{h}h {m}m")
        };
    }

    "0h 0m".to_string()
}

fn format_usage(label: &str, bucket: Option<&QuotaBucket>) -> String {
    match get_quota_pct(bucket) {
        None => format!("{label}: …"),
        Some(pct) => format!("{label}: {pct} [{}]", format_reset_duration(bucket)),
    }
}

fn main() {
    let mut raw_input = String::new();
    let _ = io::stdin().read_to_string(&mut raw_input);

    let data: Input = if !raw_input.trim().is_empty() {
        if env::var_os("AGY_STATUSLINE_DEBUG").is_some_and(|v| !v.is_empty()) {
            if let Ok(val) = serde_json::from_str::<serde_json::Value>(&raw_input) {
                if let Some(home) = env::var_os("HOME") {
                    let log_path = PathBuf::from(home).join(".gemini/antigravity-cli/statusline_last.json");
                    if let Ok(pretty) = serde_json::to_string_pretty(&val) {
                        let _ = fs::write(log_path, pretty);
                    }
                }
            }
        }
        serde_json::from_str(&raw_input).unwrap_or_default()
    } else {
        Input::default()
    };

    // 1. Folder & worktree detection
    let ws_path = data.workspace.as_ref().and_then(|ws| {
        non_empty(ws.current_dir.as_deref()).or_else(|| non_empty(ws.project_dir.as_deref()))
    });
    let fallback_cwd = env::current_dir()
        .ok()
        .map(|p| p.to_string_lossy().into_owned())
        .unwrap_or_default();
    let folder_path = ws_path
        .or_else(|| non_empty(data.cwd.as_deref()))
        .unwrap_or(&fallback_cwd);

    let git = if folder_path.is_empty() {
        GitInfo {
            toplevel: None,
            branch: None,
            linked_worktree: false,
        }
    } else {
        inspect_git(Path::new(folder_path))
    };

    let wt_name = data
        .worktree
        .as_ref()
        .and_then(|w| non_empty(w.name.as_deref()));
    let (folder, linked_worktree) = if let Some(name) = wt_name {
        (name, true)
    } else if let Some(top) = git.toplevel.as_deref() {
        (top, git.linked_worktree)
    } else {
        (basename(folder_path).unwrap_or("unknown"), false)
    };

    // 2. Branch
    let branch = data
        .vcs
        .as_ref()
        .and_then(|v| non_empty(v.branch.as_deref()))
        .map(str::to_string)
        .or(git.branch)
        .unwrap_or_else(|| "none".to_string());

    // 3. Context filled %
    let ctx_pct = data
        .context_window
        .as_ref()
        .and_then(|cw| {
            if let Some(used_p) = cw.used_percentage {
                Some(format!("{}%", used_p.round() as i64))
            } else {
                let used = cw.total_input_tokens.unwrap_or(0.0) + cw.total_output_tokens.unwrap_or(0.0);
                let total = cw.context_window_size.unwrap_or(0.0);
                (total > 0.0).then(|| format!("{}%", ((used / total) * 100.0).round() as i64))
            }
        })
        .unwrap_or_else(|| "0%".to_string());

    // 4. Usage based on selected model (Google vs Anthropic)
    let raw_model = data
        .model
        .as_ref()
        .and_then(|m| non_empty(m.display_name.as_deref()).or_else(|| non_empty(m.id.as_deref())))
        .unwrap_or("Gemini");
    let model_id = data
        .model
        .as_ref()
        .and_then(|m| m.id.as_deref())
        .unwrap_or("");
    let model_identifier = format!("{raw_model} {model_id}").to_lowercase();
    let is_anthropic = ["claude", "anthropic", "3p"]
        .iter()
        .any(|k| model_identifier.contains(k));

    let (wk_key, fh_key) = if is_anthropic {
        ("3p-weekly", "3p-5h")
    } else {
        ("gemini-weekly", "gemini-5h")
    };
    let wk_bucket = data.quota.as_ref().and_then(|q| q.get(wk_key));
    let fh_bucket = data.quota.as_ref().and_then(|q| q.get(fh_key));

    let usage_str = format!(
        "{} │ {}",
        format_usage("Week", wk_bucket),
        format_usage("5h", fh_bucket)
    );

    let icon = if linked_worktree { "\u{f1bb}" } else { "\u{f413}" }; // nf-fa-tree / nf-oct-file_directory

    println!(
        "\x1b[90m{icon} {folder} · \u{f418} {branch} · Ctx: {ctx_pct} · {usage_str}\x1b[0m"
    );
}
