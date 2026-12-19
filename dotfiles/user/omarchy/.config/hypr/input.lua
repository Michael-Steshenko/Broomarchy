-- Keep only your personal input overrides here. Uncommented settings below
-- replace Omarchy's defaults.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
  input = {
    -- Swap Alt and Super so keyd's Caps Lock hold ([hyper:A-S]) becomes SUPER + SHIFT.
    kb_options = "omarchy:shift_caps_compose,altwin:swap_alt_win",
    repeat_delay = 400,
  },
})

-- Logitech G Pro - connected wirelessly
hl.device({
  name = "logitech-g-pro-1",
  sensitivity = -0.9,
  accel_profile = "flat",
  natural_scroll = false,
  scroll_factor = 1.0,
})

-- Logitech G Pro when plugged with wire
hl.device({
  name = "logitech-g-pro-wireless-gaming-mouse-2",
  sensitivity = -0.9,
  accel_profile = "flat",
  natural_scroll = false,
  scroll_factor = 1.0,
})

-- T480 trackpoint
hl.device({
  name = "tpps/2-ibm-trackpoint",
  sensitivity = -0.15,
  natural_scroll = false,
  scroll_factor = 0.8,
})

-- T480 trackpad
hl.device({
  name = "synaptics-tm3276-022",
  enabled = false,
})
