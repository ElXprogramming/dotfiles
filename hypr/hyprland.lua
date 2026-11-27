-- =============================================================================
-- HYPRLAND LUA CONFIGURATION (Main Entry Point)
-- Target: Hyprland 0.56.2+ (Native `hl` Lua API)
--
-- LUA LESSON — Modules & `require()`:
--   In old Hyprland `.conf` files, you split configs using `source = ...`.
--   In Lua, you use `require("folder.filename")` (no `.lua` extension!).
--   Dots `.` act like directory slashes `/`, so `require("conf.monitors")`
--   loads `conf/monitors.lua` relative to this directory.
--
--   Unlike simple text copy-paste, Lua caches every required module in
--   `package.loaded` so it runs once and can return data (like `conf/vars.lua`).
-- =============================================================================

-- 1. Display layout (HDMI-A-1 + eDP-1)
require("conf.monitors")

-- 2. Environment variables & startup programs (`hyprland.start` event)
require("conf.autostart")

-- 3. Look & feel: borders, gaps, opacity, blur, shadows, animations, layouts
require("conf.look_and_feel")

-- 4. Keyboard, mouse, touchpad, gestures & per-device settings
require("conf.input")

-- 5. Keybindings (apps, screenshots, workspaces, mouse drag/resize, media keys)
require("conf.keybinds")

-- 6. Window rules (maximize suppression, XWayland drag fix, hyprland-run)
require("conf.window_rules")

-- 7. Side-by-side PDF preview pane next to Nautilus (GNOME Papers)
require("conf.pdf_preview")
