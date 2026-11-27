-- =============================================================================
-- LESSON 6: STRING CONCATENATION (`..`), RAW STRINGS (`[[...]]`),
--           NUMERIC `for` LOOPS, MODULO (`%`), AND BIND FLAGS
--
-- Key Lua features demonstrated in this file:
--   1. `local vars = require("conf.vars")` imports the table returned by
--      `conf/vars.lua`, so we can access `vars.mainMod`, `vars.terminal`, etc.
--   2. String concatenation uses TWO DOTS (`..`), NOT `+`:
--        mainMod .. " + T"   -->  "SUPER + T"
--      (In Lua, `+` is strictly for math!)
--   3. Long-bracket raw strings `[[ ... ]]` let you put BOTH single quotes `'`
--      and double quotes `"` inside shell commands without backslash escaping!
--   4. Bind flags replace old `bindr`, `binde`, `bindl`, `bindm` keywords with
--      a readable 3rd argument table:
--        bindr  -->  { release = true }
--        binde  -->  { repeating = true }
--        bindl  -->  { locked = true }
--        bindm  -->  { mouse = true }
--   5. Numeric `for` loops replace 20 repetitive workspace bind lines with 5!
--      `i % 10` is modulo (remainder): 1%10=1 ... 9%10=9, and 10%10=0!
-- =============================================================================

local vars    = require("conf.vars")
local mainMod = vars.mainMod

-- A small helper function!
-- LUA LESSON: Defining your own `local function` avoids repeating boilerplate.
-- Notice `opts` is optional — if omitted, it is `nil`, which `hl.bind` ignores.
local function exec_bind(keys, cmd, opts)
    hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end


--------------------------
---- CORE APP & WM BINDS --
--------------------------

exec_bind(mainMod .. " + T", vars.terminal)
hl.bind(mainMod .. " + Q",   hl.dsp.window.close())

-- Note: In Hyprland Lua, `hyprctl dispatch` accepts `'hl.dsp.exit()'`
exec_bind(
    mainMod .. " + M",
    "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"
)

exec_bind(mainMod .. " + E",           vars.fileManager .. " --new-window")
exec_bind(mainMod .. " + SHIFT + E",   vars.altFileManager .. " --new-window")
hl.bind(mainMod .. " + V",   hl.dsp.window.float({ action = "toggle" }))
-- exec_bind(mainMod .. " + R", "wofi --show drun")
hl.bind(mainMod .. " + P",   hl.dsp.window.pseudo())
-- hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
exec_bind(mainMod .. " + F", "firefox")

-- Launch Rofi on Super release (replaces `bindr = SUPER, SUPER_L, exec, ...`)
exec_bind(
    "SUPER + SUPER_L",
    "pkill rofi || ~/.config/rofi/launchers/type-2/launcher.sh",
    { release = true }
)

exec_bind(mainMod .. " + C", "code .")
exec_bind(mainMod .. " + A", "flatpak run com.stremio.Stremio")
exec_bind(mainMod .. " + O", "flatpak run org.vinegarhq.Sober")
exec_bind(mainMod .. " + W", "~/.config/hypr/scripts/random_wallpaper.sh")
exec_bind(mainMod .. " + U", "~/.config/hypr/scripts/toggle_music.sh")
exec_bind(mainMod .. " + N", "swaync-client -t -sw")
exec_bind(mainMod .. " + L", "hyprlock")

-- No modifier key? Just pass the key name directly (no leading comma!).
exec_bind("F8", "~/.config/hypr/scripts/autoclicker.sh")


---------------------
---- SCREENSHOTS ----
---------------------
-- LUA LESSON: `[[ ... ]]` raw strings keep single and double quotes intact!

-- 1. Print Screen: full screen -> save to ~/Pictures/Screenshots + clipboard
exec_bind(
    "Print",
    [[grim - | tee ~/Pictures/Screenshots/$(date +'%Y-%m-%d-%H%M%S_screenshot.png') | wl-copy && notify-send "Screenshot Saved" "Full screen captured"]]
)

-- 2. Super + Shift + S: select a region -> save to file + clipboard
exec_bind(
    mainMod .. " + SHIFT + S",
    [[grim -g "$(slurp)" - | tee ~/Pictures/Screenshots/$(date +'%Y-%m-%d-%H%M%S_screenshot.png') | wl-copy && notify-send "Screenshot Saved" "Region captured"]]
)


--------------------
---- MOVE FOCUS ----
--------------------
-- LUA LESSON: Loop over a small list instead of repeating 4 near-identical lines.

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end


--------------------
---- WORKSPACES ----
--------------------
-- Switch workspaces with mainMod + [1-9, 0]
-- Move active window to workspace with mainMod + SHIFT + [1-9, 0]

for i = 1, 10 do
    local key = i % 10 -- workspace 10 maps to key "0"
    hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll wheel
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))


---------------------
---- MOUSE BINDS ----
---------------------
-- Move/resize windows with mainMod + LMB/RMB and dragging (replaces `bindm`)

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })


-------------------------
---- MULTIMEDIA KEYS ----
-------------------------
-- Tip: Add `locked = true` to volume/brightness if you also want them to work
-- on the lock screen (currently matches your original `binde` / `bind` setup).

exec_bind(
    "XF86AudioRaiseVolume",
    [[pamixer -i 5 && notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i audio-volume-high -h int:value:$(pamixer --get-volume) "Volume"]],
    { repeating = true }
)

exec_bind(
    "XF86AudioLowerVolume",
    [[pamixer -d 5 && notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i audio-volume-low -h int:value:$(pamixer --get-volume) "Volume"]],
    { repeating = true }
)

exec_bind(
    "XF86AudioMute",
    [[pamixer -t && notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i audio-volume-muted "Muted"]]
)

-- Brightness (with icons!)
exec_bind(
    "XF86MonBrightnessUp",
    [[brightnessctl set 5%+ && notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i display-brightness-high -h int:value:$(brightnessctl -m | cut -d, -f4 | tr -d %) "Brightness"]],
    { repeating = true }
)

exec_bind(
    "XF86MonBrightnessDown",
    [[brightnessctl set 5%- && notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i display-brightness-low -h int:value:$(brightnessctl -m | cut -d, -f4 | tr -d %) "Brightness"]],
    { repeating = true }
)

-- Media playback (requires playerctl; `locked = true` replaces `bindl`)
exec_bind("XF86AudioNext",  "playerctl next",       { locked = true })
exec_bind("XF86AudioPause", "playerctl play-pause", { locked = true })
exec_bind("XF86AudioPlay",  "playerctl play-pause", { locked = true })
exec_bind("XF86AudioPrev",  "playerctl previous",   { locked = true })
