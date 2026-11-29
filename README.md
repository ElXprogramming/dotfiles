# Arch Linux & Hyprland (Lua) Dotfiles

> **Complete Catppuccin Mocha Wayland rice for Arch Linux — powered by Hyprland 0.56+'s native Lua configuration (`hyprland.lua`), Waybar, Rofi, SwayNC, Kitty, Eww, Starship, Fish, Fastfetch, Btop, GTK 3/4, and wallpapers — with a one-command interactive installer.**

[![Latest Release](https://img.shields.io/github/v/release/ElXprogramming/dotfiles?color=89b4fa&style=flat-square)](https://github.com/ElXprogramming/dotfiles/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/ElXprogramming/dotfiles/ci.yml?branch=main&label=CI&style=flat-square)](https://github.com/ElXprogramming/dotfiles/actions/workflows/ci.yml)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.56%2B%20Lua-00d2ff?style=flat-square)](https://hypr.land/)
[![Arch Linux](https://img.shields.io/badge/Arch-Linux-1793d1?style=flat-square&logo=archlinux&logoColor=white)](https://archlinux.org/)
[![Theme](https://img.shields.io/badge/Theme-Catppuccin%20Mocha-cba6f7?style=flat-square)](https://catppuccin.com/)
[![GitHub Stars](https://img.shields.io/github/stars/ElXprogramming/dotfiles?style=social)](https://github.com/ElXprogramming/dotfiles/stargazers)

<p align="center">
  <img src="assets/screenshots/hero-desktop.png" alt="Arch Linux Hyprland Desktop with DJ Luffy Player, Animated Zoro Terminal & Btop" width="100%" />
</p>

---

## UI Feature Showcase

### DJ Luffy Pixel-Art Pop-Out Player (Waybar + Eww)
Click the **Straw-Hat Gold headphones pill (`󰋋`)** in the top bar (or press **`Super + U`**) to slide out an animated 16-bit pixel-art DJ Luffy right underneath Waybar — with live `ON DECK` / `STANDBY` animations, pulsing neon equalizer bars, interactive seek bar, and multi-monitor focus detection.

<p align="center">
  <img src="assets/screenshots/dj-luffy-player.gif" alt="Animated DJ Luffy Pixel Pop-Out Music Player" width="600" />
</p>

### Animated 10-Member Straw Hat Terminal Crew (Kitty + Fish + Fastfetch)
Every time you open Kitty (`Super + T`) or run `fish`, a different animated 16-bit Straw Hat Pirate greets you with native Kitty GPU GIF animation, dynamic member-colored `fastfetch` keys, and a signature quote (plus `crew <name>` to summon any member on demand).

<p align="center">
  <img src="assets/screenshots/strawhat-terminal.png" alt="Kitty Terminal Side-by-Side Luffy and Zoro Fastfetch" width="100%" />
</p>

<details>
<summary>View all 10 animated Straw Hat crew sprites included in <code>fastfetch/strawhats/</code></summary>
<br />
<p align="center">
  <img src="assets/screenshots/strawhats-crew.png" alt="All 10 Straw Hat Pirates Pixel Art Roster" width="90%" />
</p>
</details>

### Launcher & Notification Center (Rofi + SwayNC)

| Rofi App Launcher (`Super` tap) | SwayNC Notification Center (`Super + N`) |
| :---: | :---: |
| ![Rofi Type-2 Launcher](assets/screenshots/rofi-launcher.png) | ![SwayNC Catppuccin Notification Panel](assets/screenshots/swaync-panel.png) |

---

## Quick Install (Arch Linux)

Clone the repository and run the interactive installer:

```bash
git clone https://github.com/ElXprogramming/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

What [`install.sh`](install.sh) does for you:
- **Automatic backups:** Every existing config in `~/.config/` is backed up to `~/.config/dotfiles-backup-<timestamp>/` before anything is touched.
- **Flexible deployment:** Choose **symlink** mode (easy updates with `git pull`) or **copy** mode (standalone files).
- **Optional package installation:** Installs official Arch packages via `pacman` and AUR packages (`eww`, `catppuccin-gtk-theme-mocha`, `catppuccin-cursors-mocha`) via `yay` or `paru`.
- **Safe partial installs:** Only links/copies `fish/config.fish` and `gtk-{3.0,4.0}/settings.ini` so your existing `fish_variables`, `conf.d`, and file-manager `bookmarks` stay untouched.
- **Auto post-setup:** Creates `~/Pictures/Screenshots`, copies wallpapers into `~/Pictures/Wallpapers`, links Catppuccin GTK-4.0 theme assets, and runs `Hyprland --verify-config`.

### Useful Installer Flags

```bash
# Preview every action safely without changing anything
./install.sh --dry-run --symlink --yes

# Non-interactive full Arch install (packages + symlinks + wallpapers)
./install.sh --symlink --packages --wallpapers --yes

# Configs only (no pacman/yay calls)
./install.sh --copy --no-packages --wallpapers --yes

# Core Hyprland desktop only (skip fish/starship/fastfetch/btop/GTK)
./install.sh --core-only --symlink --no-packages --yes
```

---

## What's Included

| Directory | Component | Highlights |
| :--- | :--- | :--- |
| [`hypr/`](hypr/) | **Hyprland (Lua 0.56+)**, **Hyprlock**, **Hyprpaper** | Modular Lua config (`hyprland.lua` + `conf/*.lua`), `.luarc.json` LSP autocomplete, `awww` wallpaper switcher, Eww music toggle, autoclicker script, plus legacy `hyprland.conf` fallback for `<0.55` |
| [`waybar/`](waybar/) | **Waybar** (`config.jsonc`, `style.css`) | Top bar with `hyprland/workspaces`, expandable media controls + clock center drawer, Bluetooth, network (`nmtui`), audio (`pamixer`), battery, tray, and SwayNC status |
| [`rofi/`](rofi/) | **Rofi** (`config.rasi`, launchers, powermenu, applets) | Multi-style launchers (`type-1`..`type-7`), power menus (`type-1`..`type-6`), utility applets (battery, brightness, screenshot, volume, mpd, quicklinks), and color palettes |
| [`swaync/`](swaync/) | **SwayNC** (`style.css`) | Catppuccin Mocha dark notification center with rounded cards and `#89b4fa` accents |
| [`kitty/`](kitty/) | **Kitty** (`kitty.conf`) | Catppuccin Mocha palette, JetBrainsMono Nerd Font, 80% translucent glass effect, hidden decorations |
| [`eww/`](eww/) | **Eww** (`eww.yuck`, `eww.scss`, pixel sprites) | Animated **DJ Luffy pixel-art pop-out music player** anchored under the top bar (`Super + U` or click top headphones pill) with reactive Playing/Standby animations, pulsing EQ, and interactive seek bar |
| [`fastfetch/`](fastfetch/) | **Fastfetch** (`config.jsonc`, 10-crew Straw Hat GIF pack) | Animated 16-bit pixel-art **Straw Hat Pirate Crew** (all 10 members!) cycling automatically on every terminal open or `fish` launch (`kitty-icat` animated GIFs + 24-bit ANSI fallback, plus `crew <name>` command) |
| [`starship/`](starship/) | **Starship** (`starship.toml`) | Powerline-style prompt with OS icon, directory, git status, Node/Rust versions, and timestamp |
| [`fish/`](fish/) | **Fish** (`config.fish`) | Interactive Starship integration + `fastfetch` greeting with random Arch/Linux puns |
| [`btop/`](btop/) | **Btop** (`btop.conf`) | Truecolor rounded-corner system monitor configuration |
| [`gtk-3.0/`](gtk-3.0/), [`gtk-4.0/`](gtk-4.0/), [`nwg-look/`](nwg-look/), [`xsettingsd/`](xsettingsd/) | **GTK & Theme Settings** | `catppuccin-mocha-lavender-standard+default`, `Papirus-Dark` icons, `catppuccin-mocha-dark-cursors` |
| [`wallpapers/`](wallpapers/) | **Wallpapers** | Curated wallpaper pack installed into `~/Pictures/Wallpapers` |

---

## Modular Hyprland Lua Structure (`hypr/`)

Hyprland 0.55+ loads `~/.config/hypr/hyprland.lua` automatically (and ignores `hyprland.conf` when `.lua` is present). If you are still on Hyprland `<0.55`, the included `hypr/hyprland.conf` works as a fallback.

```text
hypr/
├── .luarc.json           # LuaLS autocomplete via /usr/share/hypr/stubs/hl.meta.lua
├── hyprland.lua          # Entry point — loads all modules with require("conf.*")
├── conf/
│   ├── vars.lua          # Programs (kitty, nautilus, hyprlauncher) & mainMod (SUPER)
│   ├── monitors.lua      # Universal auto fallback + dual-monitor layout (HDMI-A-1, eDP-1)
│   ├── autostart.lua     # Environment variables (hl.env) & startup daemons (hyprland.start)
│   ├── look_and_feel.lua # Gaps, gradient border, blur, shadows, 5 bezier curves & 17 animations
│   ├── input.lua         # Keyboard, touchpad, 3-finger horizontal workspace gesture
│   ├── keybinds.lua      # All 56 keybinds (apps, screenshots, workspaces, media, mouse)
│   └── window_rules.lua  # Maximize suppression, XWayland drag fix, hyprland-run, 50/50 Nautilus Sushi split preview
├── hyprland.conf         # Legacy fallback for Hyprland <0.55
├── hyprlock.conf         # Catppuccin lockscreen (JetBrainsMono Nerd Font clock + blurred wallpaper)
├── hyprpaper.conf        # Optional static wallpaper config (awww-daemon is active by default)
└── scripts/
    ├── autoclicker.sh    # Toggleable ydotool autoclicker (F8)
    ├── random_wallpaper.sh # Cycles ~/Pictures/Wallpapers with wipe transition (Super + W)
    └── toggle_music.sh   # Toggles Eww music_win widget (Super + U)
```

> **Tip for VS Code / Neovim users:** Open this repo or `~/.config/hypr` with the Lua Language Server (`LuaLS`). The included `.luarc.json` automatically loads `/usr/share/hypr/stubs/hl.meta.lua` for full `hl.*` autocompletion and inline docs.

---

## Keybindings Cheat Sheet

Default `mainMod` is **`SUPER`** (configured in [`hypr/conf/vars.lua`](hypr/conf/vars.lua)).

| Shortcut | Action |
| :--- | :--- |
| `Super` *(tap / release)* | Toggle Rofi application launcher (`type-2`) |
| `Super + T` | Open terminal (`kitty`) |
| `Super + E` | Open file manager (`nautilus`) |
| `Super + F` | Open Firefox |
| `Super + C` | Open VS Code |
| `Super + Q` | Close active window |
| `Super + V` | Toggle floating window |
| `Super + P` | Toggle pseudotiling |
| `Super + L` | Lock screen (`hyprlock`) |
| `Super + N` | Toggle SwayNC notification center |
| `Super + W` | Cycle next wallpaper (`awww`) |
| `Super + U` | Toggle Eww music player widget |
| `Super + M` | Exit Hyprland (`hyprshutdown` / `hl.dsp.exit()`) |
| `Print` | Fullscreen screenshot → `~/Pictures/Screenshots/` + clipboard |
| `Super + Shift + S` | Region screenshot (`slurp` + `grim`) → file + clipboard |
| `Super + Arrow Keys` | Move window focus |
| `Super + [1–9, 0]` | Switch workspace `1–10` |
| `Super + Shift + [1–9, 0]` | Move active window to workspace `1–10` |
| `Super + S` | Toggle special workspace (`magic` scratchpad) |
| `Super + Scroll` | Cycle through existing workspaces |
| `Super + LMB / RMB Drag` | Move / resize window |
| `F8` | Toggle `ydotool` autoclicker |
| `Volume / Brightness / Media` | Adjust audio (`pamixer`), backlight (`brightnessctl`), playback (`playerctl`) |

---

## Packages Required (Arch Linux)

### Official Repositories (`pacman`)
```bash
sudo pacman -S --needed \
  hyprland hyprlock hyprpaper hyprlauncher hyprshutdown \
  waybar rofi swaync kitty nautilus sushi papers awww \
  grim slurp wl-clipboard pamixer brightnessctl playerctl libnotify \
  network-manager-applet blueman polkit-gnome \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  pipewire pipewire-pulse wireplumber \
  fastfetch starship btop fish nwg-look xsettingsd qt6ct ydotool \
  ttf-jetbrains-mono-nerd otf-font-awesome papirus-icon-theme
```

### AUR (`yay` or `paru`)
```bash
yay -S --needed eww catppuccin-gtk-theme-mocha catppuccin-cursors-mocha
```

---

## Post-Install Customization

1. **Monitors:** `hypr/conf/monitors.lua` includes an `auto` fallback so any monitor works right away. Run `hyprctl monitors` and edit [`hypr/conf/monitors.lua`](hypr/conf/monitors.lua) to match your own displays and scaling.
2. **Validate Lua config anytime:**
   ```bash
   Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
   ```
3. **Lockscreen avatar (optional):** Place a square PNG at `~/.face.icon` to display your profile picture in `hyprlock`.
4. **Switching from `.conf` to `.lua`:** Log out of Hyprland and log back in once so Hyprland initializes its Lua runtime.

---

## Manual Installation (Without `install.sh`)

```bash
git clone https://github.com/ElXprogramming/dotfiles.git ~/dotfiles
mkdir -p ~/.config ~/Pictures/Screenshots ~/Pictures/Wallpapers

for dir in hypr waybar rofi swaync kitty eww fastfetch btop nwg-look xsettingsd; do
  ln -s ~/dotfiles/$dir ~/.config/$dir
done

ln -s ~/dotfiles/starship/starship.toml ~/.config/starship.toml
mkdir -p ~/.config/fish ~/.config/gtk-3.0 ~/.config/gtk-4.0
ln -s ~/dotfiles/fish/config.fish ~/.config/fish/config.fish
ln -s ~/dotfiles/gtk-3.0/settings.ini ~/.config/gtk-3.0/settings.ini
ln -s ~/dotfiles/gtk-4.0/settings.ini ~/.config/gtk-4.0/settings.ini
cp -a ~/dotfiles/wallpapers/. ~/Pictures/Wallpapers/
```

---

## Contributing

Suggestions and fixes are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md).
