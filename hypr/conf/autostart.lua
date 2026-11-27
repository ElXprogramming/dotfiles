-- =============================================================================
-- LESSON 3: LISTS, `ipairs` LOOPS, 1-BASED INDEXING, AND EVENT CALLBACKS
--
-- Three huge Lua concepts appear in this file:
--   1. Array-like tables (lists): `{ "swaync", "waybar", ... }`
--      IMPORTANT: Lua arrays start at index 1, NOT 0!
--      So in `{ "XCURSOR_SIZE", "24" }`, `pair[1]` is "XCURSOR_SIZE" and
--      `pair[2]` is "24".
--   2. `for _, item in ipairs(list) do ... end`:
--      Loops through a list in order (`1, 2, 3, ...`). The underscore `_` is a
--      convention meaning "I don't need the index number, just the value."
--   3. Anonymous functions (callbacks): `function() ... end`
--      `hl.on("hyprland.start", function() ... end)` passes a function as an
--      argument to run ONLY once when Hyprland starts (replacing `exec-once`).
--      (If you called `hl.exec_cmd(...)` at the top level outside `hl.on`, it
--      would re-run on every config reload!)
-- =============================================================================

-----------------------------
---- ENVIRONMENT VARIABLES ---
-----------------------------
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

local env_vars = {
    { "MOZ_ENABLE_WAYLAND",   "1" },
    { "XCURSOR_SIZE",         "24" },
    { "HYPRCURSOR_SIZE",      "24" },
    { "GDK_SCALE",            "1" },
    { "GDK_BACKEND",          "wayland,x11,*" },
    { "GSK_RENDERER",         "gl" },
    { "QT_QPA_PLATFORM",      "wayland" },
    { "QT_QPA_PLATFORMTHEME", "qt6ct" },
    { "XDG_MENU_PREFIX",      "arch-" }, -- Enables Dolphin "Open With" & file associations on Arch
    { "GTK_THEME",            "catppuccin-mocha-lavender-standard+default" },

    -- Carried over verbatim from line 73 of your original hyprland.conf.
    -- Note: This looks like a leftover `gsettings` command rather than a real
    -- environment variable; you can safely comment out or delete this line if
    -- you don't need it.
    { "SCHEMA",               "org.gnome.desktop.interface.color-scheme,prefer-dark" },
}

for _, pair in ipairs(env_vars) do
    hl.env(pair[1], pair[2])
end


-------------------
---- AUTOSTART ----
-------------------
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

local autostart_cmds = {
    "swaync",
    "waybar",
    "nm-applet --indicator",
    "blueman-applet",
    -- "hyprpaper",
    "awww-daemon --format xrgb",
    -- "~/.config/hypr/wallpaper_bridge.sh",
}

hl.on("hyprland.start", function()
    for _, cmd in ipairs(autostart_cmds) do
        hl.exec_cmd(cmd)
    end
end)


---------------------
---- PERMISSIONS ----
---------------------
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Permission changes require a Hyprland restart (not applied on-the-fly).
--
-- hl.config({
--     ecosystem = {
--         enforce_permissions = true,
--     },
-- })
--
-- hl.permission({ binary = "/usr/(bin|local/bin)/grim", type = "screencopy", mode = "allow" })
-- hl.permission({ binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
-- hl.permission({ binary = "/usr/(bin|local/bin)/hyprpm", type = "plugin", mode = "allow" })
