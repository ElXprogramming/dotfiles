-- =============================================================================
-- LESSON 2: CALLING FUNCTIONS WITH TABLE ARGUMENTS (`hl.monitor`)
--
-- In old Hyprland `.conf`:
--   monitor = HDMI-A-1, 1920x1080@60, 0x0, 1
--
-- In Lua:
--   Hyprland exposes a built-in global table named `hl`.
--   `hl.monitor({ ... })` calls the `monitor` function inside `hl` and passes
--   a single table with named keys (`key = value`).
--
--   Types you see here:
--     - Strings: "HDMI-A-1", "preferred", "auto"
--     - Numbers: 1, 1.33  (Lua handles integers and floats seamlessly)
--   Trailing commas on the last item in a table are allowed (and great style!).
-- =============================================================================

-- Universal fallback so this config works out-of-the-box on any monitor name.
-- Run `hyprctl monitors` on your machine to customize specific outputs below.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- External monitor on the left (origin 0x0)
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1,
})

-- Built-in laptop display (placed automatically to the right of HDMI-A-1)
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1.33,
})
