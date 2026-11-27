-- =============================================================================
-- LESSON 7: WINDOW RULES & HANDLE OBJECTS (`:` METHOD SYNTAX)
--
-- In old Hyprland `.conf`:
--   windowrule {
--       name = suppress-maximize-events
--       match:class = .*
--       suppress_event = maximize
--   }
--
-- In Lua:
--   - `match:*` properties live cleanly inside a nested `match = { ... }` table.
--   - `hl.window_rule(...)` returns a rule handle object! You can optionally
--     store it in a `local` variable and call methods on it with a colon `:`,
--     like `rule:set_enabled(false)` (a classic Lua OOP feature where `a:b(x)`
--     is shorthand for `a.b(a, x)`).
-- =============================================================================

-- Ignore maximize requests from all apps
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

-- Fix dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Position & float hyprland-run
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- GNOME Sushi quick previewer for Nautilus (press Spacebar on any file,
-- then use arrow keys in Nautilus to browse images, PDFs, videos & text live)
hl.window_rule({
    name             = "nautilus-sushi-preview",
    match            = { class = "^org\\.gnome\\.NautilusPreviewer$" },

    float            = true,
    center           = true,
    no_initial_focus = true,
})

-- "Smart gaps" / "No gaps when only" (kept commented out, same as your .conf)
-- Uncomment all lines below if you want to enable it:
--
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name        = "no-gaps-wtv1",
--     match       = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name        = "no-gaps-f1",
--     match       = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
