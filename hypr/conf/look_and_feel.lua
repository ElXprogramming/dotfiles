-- =============================================================================
-- LESSON 4: NESTED TABLES, BOOLEANS, GRADIENTS, CURVES & ANIMATIONS
--
-- In old Hyprland `.conf`:
--   general {
--       gaps_in = 5
--       col.active_border = rgba(33ccffee) rgba(00ff99ee) 45deg
--   }
--
-- In Lua:
--   - Nested `.conf` blocks become nested Lua tables inside `hl.config({ ... })`.
--   - Dotted names like `col.active_border` become a nested sub-table:
--       col = { active_border = ... }
--   - Booleans are strictly `true` or `false` (no more `yes, please :)`!).
--   - Gradients become structured tables:
--       { colors = { "rgba(...)", "rgba(...)" }, angle = 45 }
--   - Curves and animations use dedicated API functions: `hl.curve` and
--     `hl.animation`.
-- =============================================================================

hl.config({
    -- https://wiki.hypr.land/Configuring/Basics/Variables/#general
    general = {
        gaps_in     = 5,
        gaps_out    = 20,
        border_size = 2,

        col = {
            active_border = {
                colors = { "rgba(33ccffee)", "rgba(00ff99ee)" },
                angle  = 45,
            },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders/gaps
        resize_on_border = false,

        -- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/
        allow_tearing = false,

        layout = "dwindle",
    },

    -- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Transparency of focused and unfocused windows
        active_opacity   = 0.95,
        inactive_opacity = 0.8,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    -- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
    animations = {
        enabled = true,
    },

    -- https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/
    dwindle = {
        -- Note: `pseudotile` was removed as a config option in Hyprland 0.55+
        -- (pseudotiling is still toggled per-window with `hl.dsp.window.pseudo()`).
        preserve_split = true,
    },

    -- https://wiki.hypr.land/Configuring/Layouts/Master-Layout/
    master = {
        new_status = "master",
    },

    -- https://wiki.hypr.land/Configuring/Basics/Variables/#misc
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },

    -- Moved from `misc:vfr` to `debug:vfr` in newer Hyprland
    debug = {
        vfr = false,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})


----------------------------------
---- ANIMATION CURVES & TREES ----
----------------------------------
-- Bezier curves take two control points: { { x0, y0 }, { x1, y1 } }
-- (a table containing two 2-element tables!).

hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1    }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear",         { type = "bezier", points = { { 0,    0    }, { 1,    1 } } })
hl.curve("almostLinear",   { type = "bezier", points = { { 0.5,  0.5  }, { 0.75, 1 } } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0    }, { 0.1,  1 } } })

-- Animation rules (1-to-1 match with your original hyprland.conf)
local anims = {
    { leaf = "global",        enabled = true, speed = 10,   bezier = "default" },
    { leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" },
    { leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" },
    { leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" },
    { leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" },
    { leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" },
    { leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" },
    { leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" },
    { leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" },
    { leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" },
    { leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" },
    { leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" },
    { leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" },
    { leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" },
    { leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" },
    { leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" },
    { leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" },
}

-- LUA LESSON: Since each item in `anims` is already a valid table for
-- `hl.animation(...)`, we can loop over them cleanly instead of repeating
-- `hl.animation(...)` 17 times!
for _, anim in ipairs(anims) do
    hl.animation(anim)
end
