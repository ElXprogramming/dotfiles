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

-- GNOME Sushi 50/50 side-by-side preview pane for Nautilus:
-- Press Spacebar on any file in Nautilus -> Hyprland splits Nautilus 50/50
-- (left: Nautilus files, right: live Sushi preview for PDFs, images, videos).
-- Focus stays in Nautilus so arrow keys flip through files live; press Spacebar
-- again to close the preview and expand Nautilus back to full width.
hl.window_rule({
    name             = "nautilus-sushi-split-preview",
    match            = { class = "^org\\.gnome\\.NautilusPreviewer$" },

    float            = false,
    no_initial_focus = true,
})

hl.on("window.open_early", function(new_win)
    if not new_win then return end
    local cls = (new_win.class or new_win.initial_class or ""):lower()
    if cls ~= "org.gnome.nautiluspreviewer" then return end

    -- If Nautilus is active (or on the active workspace), anchor the split right
    local active = hl.get_active_window()
    if active then
        local active_cls = (active.class or active.initial_class or ""):lower()
        if active_cls == "org.gnome.nautilus" then
            hl.dispatch(hl.dsp.layout("preselect r"))
            return
        end
    end

    local ws = (new_win.workspace) or (active and active.workspace) or hl.get_active_workspace()
    if not ws or not ws.id then return end

    for _, w in ipairs(hl.get_windows({ workspace = ws.id })) do
        local w_cls = (w.class or w.initial_class or ""):lower()
        if w_cls == "org.gnome.nautilus" then
            hl.dispatch(hl.dsp.focus({ window = w }))
            hl.dispatch(hl.dsp.layout("preselect r"))
            return
        end
    end
end)

-- DJ Luffy Eww pop-out music player: smooth slide down from the top bar + blur
hl.layer_rule({
    name         = "eww-music-popout-anim",
    match        = { namespace = "^eww-music-popout$" },
    animation    = "slide top",
    blur         = true,
    ignore_alpha = 0.55,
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
