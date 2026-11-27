-- =============================================================================
-- LESSON 5: INPUT, GESTURES & PER-DEVICE CONFIG TABLES
--
-- Notice you can call `hl.config({ ... })` multiple times across different
-- files — each call merges the options you specify without wiping others.
-- =============================================================================

hl.config({
    -- https://wiki.hypr.land/Configuring/Basics/Variables/#input
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0, -- -1.0 to 1.0, 0 means no modification

        touchpad = {
            natural_scroll = false,
        },
    },
})

-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Example per-device config from your original hyprland.conf.
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/
-- Tip: Safe to comment out or delete if you don't own `epic-mouse-v1`.
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})
