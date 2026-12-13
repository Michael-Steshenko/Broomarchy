-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.
--
-- Note: Caps Lock hold (keyd [hyper:A-S] + altwin:swap_alt_win) = SUPER + SHIFT.
--
-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- Personal app & web app overrides.
hl.unbind("SUPER + SHIFT + I") -- Default: Switch input language back
o.bind("SUPER + SHIFT + I", "Gemini", { webapp = "https://gemini.google.com", focus = true })

hl.unbind("SUPER + SHIFT + M") -- Default: Music (Spotify)
o.bind("SUPER + SHIFT + M", "Mail", { launch = "thunderbird", focus = "thunderbird" })

hl.unbind("SUPER + SHIFT + A") -- Default: ChatGPT
o.bind("SUPER + SHIFT + A", "Apple Music", { webapp = "https://music.apple.com/", focus = true })

hl.unbind("SUPER + SHIFT + E") -- Default: Email (HEY)
hl.unbind("SUPER + SHIFT + ALT + E") -- Default: New email (HEY)
hl.unbind("SUPER + SHIFT + W") -- Default: Omawrite (moved to E)
o.bind("SUPER + SHIFT + E", "Omawrite", { launch = "omawrite" })

-- SUPER + Q quits the app across all workspaces (like macOS Cmd + Q).
hl.unbind("SUPER + Q") -- Default: Close window
hl.bind("SUPER + Q", function()
  local win = hl.get_active_window()
  if not win then return end
  local target_class = win.class
  local pids = {}
  for _, w in ipairs(hl.get_windows()) do
    if w.class == target_class then
      pids[w.pid] = true
    end
  end
  for pid, _ in pairs(pids) do
    hl.dispatch(hl.dsp.exec_cmd("kill " .. pid))
  end
end, { desc = "Quit app" })

-- SUPER + W closes tab in Chromium, otherwise closes the window (like macOS Cmd + W).
hl.unbind("SUPER + W") -- Default: Close window
hl.bind("SUPER + W", function()
  local win = hl.get_active_window()
  if win and (win.class:lower():find("chromium") or win.class:lower():find("chrome")) then
    hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "W", state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "W", state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  else
    hl.dispatch(hl.dsp.window.close())
  end
end, { desc = "Close window/tab" })
