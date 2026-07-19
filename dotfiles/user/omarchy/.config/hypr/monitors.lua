-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and resolutions possible: hyprctl monitors all

-- Should work for 1080p 24/27 inch monitors
local m_24_inch_1080p = {
    gdk_scale = 2,
    monitor_scale = 1.66667,
    monitor_mode = "preferred",
    monitor_position = "auto"
}

local m_27_inch_1440p = {
    gdk_scale = 2,
    monitor_scale = 2,
    monitor_mode = "2560x1440@60",
    monitor_position = "auto-center-up"
}


-- Optimized for retina-class 2x displays, like 13" 2.8K, 27" 5K, 32" 6K.
-- local omarchy_gdk_scale = 2
-- local omarchy_monitor_scale = "auto"

-- Good compromise for 27" or 32" 4K monitors (but fractional!): monitor scale 1.6, GDK scale 1.75.
-- local omarchy_gdk_scale = 1.75
-- local omarchy_monitor_scale = 1.6


-- Built-in Monitor (eDP-1) at 0x0
hl.monitor({ output = "eDP-1", mode = m_24_inch_1080p.monitor_mode, position = m_24_inch_1080p.monitor_position, scale = m_24_inch_1080p.monitor_scale })

-- External Monitor (Lenovo T27h-2L - 27" 1440p )
hl.monitor({ output = "desc:Lenovo Group Limited LEN T27h-2L VNA84V66", mode = m_27_inch_1440p.monitor_mode, position = m_27_inch_1440p.monitor_position, scale = m_27_inch_1440p.monitor_scale })

-- Fallback for any other monitors
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("GDK_SCALE", tostring(m_24_inch_1080p.gdk_scale))

-- Portrait/rotated secondary monitor (transform: 1 = 90°, 3 = 270°)
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, transform = 1 })
