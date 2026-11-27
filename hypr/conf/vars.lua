-- =============================================================================
-- LESSON 1: VARIABLES, `local`, AND RETURNING A MODULE TABLE
--
-- In old Hyprland `.conf`:
--   $terminal = kitty
--   $mainMod = SUPER
--
-- In Lua:
--   - Always prefer `local` over globals! Without `local`, a variable leaks
--     into the global environment (`_G`).
--   - Tables `{ ... }` are Lua's ONLY data structure — they work as objects,
--     dictionaries/maps, lists/arrays, and modules.
--   - A standard Lua idiom for sharing values across files is to create a
--     table `local M = { ... }` and `return M` at the bottom of the file.
-- =============================================================================

local M = {
    -- Core programs
    terminal       = "kitty",
    fileManager    = "dolphin",
    altFileManager = "nautilus",
    menu           = "hyprlauncher",

    -- Main modifier key ("Windows" / Super key)
    mainMod        = "SUPER",
}

return M
