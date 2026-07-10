-- Application bindings.
o.bind("SUPER + RETURN", "Terminal", { omarchy = "terminal" })
o.bind("SUPER + ALT + RETURN", "Tmux", { omarchy = "terminal-tmux" })
o.bind("SUPER + SHIFT + RETURN", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + F", "File manager", { omarchy = "nautilus" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { omarchy = "nautilus-cwd" })
o.bind("SUPER + SHIFT + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", { omarchy = "browser --private" })
o.bind("SUPER + SHIFT + M", "Apple Music", { webapp = "https://music.apple.com/" })
o.bind("SUPER + SHIFT + ALT + M", "Music TUI", { tui = "cliamp", focus = true })
o.bind("SUPER + SHIFT + E", "Editor", { omarchy = "editor" })
o.bind("SUPER + SHIFT + D", "Docker", { tui = "lazydocker" })
o.bind("SUPER + SHIFT + G", "Signal", { launch = "signal-desktop", focus = "^signal$" })
o.bind("SUPER + SHIFT + O", "Obsidian", { launch = "obsidian", focus = "^obsidian$" })
o.bind("SUPER + SHIFT + W", "Typora", { launch = "typora --enable-wayland-ime" })
o.bind("SUPER + SHIFT + SLASH", "Passwords", { launch = "1password" })
o.bind("SUPER + SHIFT + T", "Activity", { tui = "btop" })

-- Web app bindings.
o.bind("SUPER + SHIFT + A", "Gemini", { webapp = "https://gemini.google.com" })
o.bind("SUPER + SHIFT + ALT + A", "Grok", { webapp = "https://grok.com" })
o.bind("SUPER + SHIFT + C", "Calendar", { webapp = "https://app.hey.com/calendar/weeks/" })
o.bind("SUPER + SHIFT + E", "Email", { webapp = "https://app.hey.com" })
o.bind("SUPER + SHIFT + Y", "YouTube", { webapp = "https://youtube.com/" })
o.bind("SUPER + SHIFT + ALT + G", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
o.bind("SUPER + SHIFT + CTRL + G", "Google Messages", { webapp = "https://messages.google.com/web/conversations", focus = true })
o.bind("SUPER + SHIFT + P", "Google Photos", { webapp = "https://photos.google.com/", focus = true })
o.bind("SUPER + SHIFT + S", "Google Maps", { webapp = "https://maps.google.com/", focus = true })
o.bind("SUPER + SHIFT + X", "X", { webapp = "https://x.com/" })
o.bind("SUPER + SHIFT + ALT + X", "X Post", { webapp = "https://x.com/compose/post" })

-- Add extra bindings below.

-- Remap window group cycling from Super+Alt+Tab to Ctrl+Tab
-- these are the same binding Chromium uses for tab switching
-- to create a window group use Super+G
hl.unbind("SUPER + ALT + SHIFT + TAB")
hl.bind("CTRL + TAB", hl.dsp.group.next(), { desc = "Next in group" })
hl.bind("CTRL + SHIFT + TAB", hl.dsp.group.prev(), { desc = "Prev in group" })

-- SUPER + Q quits the app across all workspaces (like MacOS Cmd + Q).
hl.unbind("SUPER + W")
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

-- SUPER + W closes tab in Chromium, otherwise closes the window (Like MacOS Cmd + W).
hl.bind("SUPER + W", function()
    local win = hl.get_active_window()
    if win and (win.class:lower():find("chromium") or win.class:lower():find("chrome")) then
        hl.timer(function()
            hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL", key = "W", window = "activewindow" }))
        -- 1 ms timeout prevents the w key from being "stuck" after shortcut activation
        end, { timeout = 1, type = "oneshot" })
    else
        hl.dispatch(hl.dsp.window.close())
    end
end, { desc = "Close window/tab" })

-- TODO add mail app, Thunderbird or Omarchy default?
-- TODO add Calendar app, Thunderbird? or Omarchy default?

-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Overwrite existing bindings with hl.unbind() first if needed.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { omarchy = "walker -m symbols" })
