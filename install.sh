#!/usr/bin/env bash
# =============================================================================
# Arch Linux + Hyprland (Lua) Dotfiles Installer
# Repository: https://github.com/ElXprogramming/dotfiles
#
# Safely backs up existing ~/.config entries before symlinking or copying,
# optionally installs Arch/AUR packages, copies wallpapers, and links GTK-4.0
# Catppuccin Mocha theme files when available.
# =============================================================================

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$CONFIG_DIR/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
BACKUP_USED=0

# --- Colors ------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_BLUE=$'\033[1;34m'
    C_GREEN=$'\033[1;32m'
    C_YELLOW=$'\033[1;33m'
    C_RED=$'\033[1;31m'
    C_CYAN=$'\033[1;36m'
    C_DIM=$'\033[2m'
    C_RESET=$'\033[0m'
else
    C_BLUE="" C_GREEN="" C_YELLOW="" C_RED="" C_CYAN="" C_DIM="" C_RESET=""
fi

info() { printf "%s[INFO]%s %s\n" "$C_BLUE" "$C_RESET" "$*"; }
ok()   { printf "%s[ OK ]%s %s\n" "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf "%s[WARN]%s %s\n" "$C_YELLOW" "$C_RESET" "$*"; }
err()  { printf "%s[ERR ]%s %s\n" "$C_RED" "$C_RESET" "$*" >&2; }

# --- Package Lists (Arch Linux) ----------------------------------------------
PACMAN_CORE_PKGS=(
    hyprland
    hyprlock
    hyprpaper
    hyprlauncher
    hyprshutdown
    waybar
    rofi
    swaync
    kitty
    dolphin
    kdegraphics-thumbnailers
    ffmpegthumbs
    kio-extras
    archlinux-xdg-menu
    breeze-icons
    nautilus
    sushi
    papers
    awww
    grim
    slurp
    wl-clipboard
    pamixer
    brightnessctl
    playerctl
    libnotify
    network-manager-applet
    blueman
    polkit-gnome
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    pipewire
    pipewire-pulse
    wireplumber
)

PACMAN_EXTRA_PKGS=(
    fastfetch
    starship
    btop
    fish
    nwg-look
    xsettingsd
    qt6ct
    ydotool
    ttf-jetbrains-mono-nerd
    otf-font-awesome
    papirus-icon-theme
)

AUR_PKGS=(
    eww
    catppuccin-gtk-theme-mocha
    catppuccin-cursors-mocha
)

# --- Defaults & CLI Flags ----------------------------------------------------
INSTALL_MODE=""          # "symlink" or "copy"
INSTALL_PACKAGES=""      # "yes" or "no"
INSTALL_WALLPAPERS=""    # "yes" or "no"
INSTALL_CORE="yes"
INSTALL_SHELL="yes"
INSTALL_GTK="yes"
SET_FISH_SHELL=""        # "yes" or "no"
ASSUME_YES=0
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Interactive installer for ElXprogramming's Arch Linux + Hyprland (Lua) dotfiles.

Options:
  --symlink           Symlink configs into ~/.config (easy updates via `git pull`)
  --copy              Copy configs into ~/.config (standalone, independent of repo)
  --packages          Install required Arch Linux (pacman) & AUR packages
  --no-packages       Skip package installation
  --wallpapers        Copy wallpapers into ~/Pictures/Wallpapers
  --no-wallpapers     Skip copying wallpapers
  --core-only         Install only core desktop configs (hypr, waybar, rofi, swaync, kitty, eww)
  --yes, -y           Non-interactive mode (accept defaults for unset prompts)
  --dry-run           Preview actions without making any filesystem changes
  --help, -h          Show this help message and exit

Examples:
  ./install.sh                                  # Guided interactive setup
  ./install.sh --symlink --packages --yes       # Full Arch setup using symlinks
  ./install.sh --copy --no-packages --yes       # Copy configs only (no pacman calls)
  ./install.sh --dry-run --symlink --yes        # Preview every step safely
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --symlink)       INSTALL_MODE="symlink" ;;
        --copy)          INSTALL_MODE="copy" ;;
        --packages)      INSTALL_PACKAGES="yes" ;;
        --no-packages)   INSTALL_PACKAGES="no" ;;
        --wallpapers)    INSTALL_WALLPAPERS="yes" ;;
        --no-wallpapers) INSTALL_WALLPAPERS="no" ;;
        --core-only)     INSTALL_SHELL="no"; INSTALL_GTK="no" ;;
        --yes|-y)        ASSUME_YES=1 ;;
        --dry-run)       DRY_RUN=1 ;;
        --help|-h)       usage; exit 0 ;;
        *)               err "Unknown option: $1"; usage; exit 1 ;;
    esac
    shift
done

# --- Helpers -----------------------------------------------------------------
run_cmd() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf "%s[DRY-RUN]%s %s\n" "$C_DIM" "$C_RESET" "$*"
    else
        "$@"
    fi
}

ask_yes_no() {
    local prompt="$1"
    local default="${2:-y}"
    local hint="[Y/n]"
    [[ "$default" == "n" ]] && hint="[y/N]"

    if [[ "$ASSUME_YES" -eq 1 ]]; then
        [[ "$default" == "y" ]] && return 0 || return 1
    fi

    local reply=""
    read -r -p "${C_CYAN}?${C_RESET} ${prompt} ${hint}: " reply || true
    reply="${reply:-$default}"
    [[ "$reply" =~ ^[Yy]$ ]]
}

backup_path() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        local rel="${target#"$CONFIG_DIR"/}"
        local dest="$BACKUP_DIR/$rel"
        if [[ "$BACKUP_USED" -eq 0 ]]; then
            info "Creating backup directory: $BACKUP_DIR"
            BACKUP_USED=1
        fi
        run_cmd mkdir -p "$(dirname "$dest")"
        run_cmd mv "$target" "$dest"
        ok "Backed up $target -> $dest"
    fi
}

deploy_dir() {
    local name="$1"
    local src="$REPO_DIR/$name"
    local dst="$CONFIG_DIR/$name"

    if [[ ! -d "$src" ]]; then
        warn "Source directory missing, skipping: $src"
        return
    fi

    # Skip if already symlinked to the exact repo target
    if [[ "$INSTALL_MODE" == "symlink" && -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        ok "Already linked: $dst -> $src"
        return
    fi

    backup_path "$dst"
    run_cmd mkdir -p "$(dirname "$dst")"

    if [[ "$INSTALL_MODE" == "symlink" ]]; then
        run_cmd ln -s "$src" "$dst"
        ok "Linked $dst -> $src"
    else
        run_cmd cp -a "$src" "$dst"
        ok "Copied $src -> $dst"
    fi
}

deploy_file() {
    local src="$1"
    local dst="$2"

    if [[ ! -f "$src" ]]; then
        warn "Source file missing, skipping: $src"
        return
    fi

    if [[ "$INSTALL_MODE" == "symlink" && -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        ok "Already linked: $dst -> $src"
        return
    fi

    backup_path "$dst"
    run_cmd mkdir -p "$(dirname "$dst")"

    if [[ "$INSTALL_MODE" == "symlink" ]]; then
        run_cmd ln -s "$src" "$dst"
        ok "Linked $dst -> $src"
    else
        run_cmd cp -a "$src" "$dst"
        ok "Copied $src -> $dst"
    fi
}

install_packages() {
    if ! command -v pacman >/dev/null 2>&1; then
        warn "'pacman' not found — skipping Arch package installation. Install dependencies manually for your distro."
        return
    fi

    local pkgs=("${PACMAN_CORE_PKGS[@]}")
    if [[ "$INSTALL_SHELL" == "yes" || "$INSTALL_GTK" == "yes" ]]; then
        pkgs+=("${PACMAN_EXTRA_PKGS[@]}")
    fi

    info "Installing official Arch packages via pacman..."
    run_cmd sudo pacman -S --needed "${pkgs[@]}"

    local aur_helper=""
    if command -v yay >/dev/null 2>&1; then
        aur_helper="yay"
    elif command -v paru >/dev/null 2>&1; then
        aur_helper="paru"
    fi

    if [[ -n "$aur_helper" ]]; then
        info "Installing AUR packages via $aur_helper (${AUR_PKGS[*]})..."
        run_cmd "$aur_helper" -S --needed "${AUR_PKGS[@]}"
    else
        warn "Neither 'yay' nor 'paru' found. Install AUR packages manually for the full Catppuccin theme & Eww widget:"
        printf "       %s\n" "yay -S --needed ${AUR_PKGS[*]}"
    fi
}

setup_gtk4_theme_links() {
    local theme_dir="/usr/share/themes/catppuccin-mocha-lavender-standard+default/gtk-4.0"
    if [[ ! -d "$theme_dir" ]]; then
        warn "Catppuccin GTK4 theme not found at $theme_dir yet (install AUR package 'catppuccin-gtk-theme-mocha', then re-run or apply via nwg-look)."
        return
    fi

    run_cmd mkdir -p "$CONFIG_DIR/gtk-4.0"
    for item in assets gtk.css gtk-dark.css; do
        if [[ -e "$theme_dir/$item" ]]; then
            local target="$CONFIG_DIR/gtk-4.0/$item"
            if [[ -L "$target" ]]; then
                run_cmd rm -f "$target"
            elif [[ -e "$target" ]]; then
                backup_path "$target"
            fi
            run_cmd ln -s "$theme_dir/$item" "$target"
        fi
    done
    ok "Linked Catppuccin Mocha Lavender GTK-4.0 theme assets"
}

# --- Banner ------------------------------------------------------------------
printf "\n%s============================================================%s\n" "$C_BLUE" "$C_RESET"
printf "%s   Arch Linux + Hyprland (Lua) Dotfiles Installer%s\n" "$C_CYAN" "$C_RESET"
printf "%s   Catppuccin Mocha | Hyprland 0.56+ | Waybar | Rofi | SwayNC%s\n" "$C_DIM" "$C_RESET"
printf "%s============================================================%s\n\n" "$C_BLUE" "$C_RESET"

[[ "$DRY_RUN" -eq 1 ]] && warn "Running in DRY-RUN mode — no changes will be written."

if [[ "$EUID" -eq 0 ]]; then
    err "Please do not run this script as root. Run as your regular user (sudo will be requested only if installing packages)."
    exit 1
fi

# --- Interactive Prompts -----------------------------------------------------
if [[ -z "$INSTALL_MODE" ]]; then
    if [[ "$ASSUME_YES" -eq 1 ]]; then
        INSTALL_MODE="symlink"
    else
        printf "%s?%s How would you like to install the config files?\n" "$C_CYAN" "$C_RESET"
        printf "  1) Symlink into ~/.config  %s(Recommended — pull updates anytime with git pull)%s\n" "$C_DIM" "$C_RESET"
        printf "  2) Copy into ~/.config     %s(Standalone files, independent of this repo)%s\n" "$C_DIM" "$C_RESET"
        read -r -p "Select [1/2] (default 1): " mode_choice || true
        case "${mode_choice:-1}" in
            2) INSTALL_MODE="copy" ;;
            *) INSTALL_MODE="symlink" ;;
        esac
    fi
fi

if [[ -z "$INSTALL_PACKAGES" ]]; then
    if ask_yes_no "Install Arch Linux & AUR packages (Hyprland, Waybar, Rofi, SwayNC, Kitty, fonts, Catppuccin theme)?" "n"; then
        INSTALL_PACKAGES="yes"
    else
        INSTALL_PACKAGES="no"
    fi
fi

if [[ "$ASSUME_YES" -eq 0 && "$INSTALL_SHELL" == "yes" ]]; then
    if ! ask_yes_no "Install terminal & shell configs (fastfetch, starship, btop, fish)?" "y"; then
        INSTALL_SHELL="no"
    fi
fi

if [[ "$ASSUME_YES" -eq 0 && "$INSTALL_GTK" == "yes" ]]; then
    if ! ask_yes_no "Install GTK & theme settings (gtk-3.0, gtk-4.0, nwg-look, xsettingsd)?" "y"; then
        INSTALL_GTK="no"
    fi
fi

if [[ -z "$INSTALL_WALLPAPERS" ]]; then
    if ask_yes_no "Copy included wallpapers into ~/Pictures/Wallpapers?" "y"; then
        INSTALL_WALLPAPERS="yes"
    else
        INSTALL_WALLPAPERS="no"
    fi
fi

printf "\n"
info "Configuration summary:"
printf "  • Mode:        %s\n" "$INSTALL_MODE"
printf "  • Packages:    %s\n" "$INSTALL_PACKAGES"
printf "  • Core UI:     %s (hypr [Lua], waybar, rofi, swaync, kitty, eww)\n" "$INSTALL_CORE"
printf "  • Shell/CLI:   %s (fastfetch, starship, btop, fish)\n" "$INSTALL_SHELL"
printf "  • GTK/Theming: %s (gtk-3.0, gtk-4.0, nwg-look, xsettingsd)\n" "$INSTALL_GTK"
printf "  • Wallpapers:  %s\n\n" "$INSTALL_WALLPAPERS"

if [[ "$ASSUME_YES" -eq 0 ]]; then
    if ! ask_yes_no "Proceed with installation?" "y"; then
        info "Installation cancelled. No changes were made."
        exit 0
    fi
fi

# --- 1. Packages -------------------------------------------------------------
if [[ "$INSTALL_PACKAGES" == "yes" ]]; then
    install_packages
fi

# --- 2. Directories ----------------------------------------------------------
run_cmd mkdir -p "$CONFIG_DIR" "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers" "$HOME/.cache"

# --- 3. Deploy Core Desktop Configs ------------------------------------------
if [[ "$INSTALL_CORE" == "yes" ]]; then
    info "Deploying core desktop configs ($INSTALL_MODE mode)..."
    for dir in hypr waybar rofi swaync kitty eww; do
        deploy_dir "$dir"
    done

    # Ensure scripts are executable
    if [[ "$DRY_RUN" -eq 0 ]]; then
        chmod +x "$CONFIG_DIR/hypr/scripts/"*.sh 2>/dev/null || true
        find "$CONFIG_DIR/rofi" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
        if command -v xdg-mime >/dev/null 2>&1; then
            xdg-mime default org.gnome.Papers.desktop application/pdf 2>/dev/null || true
            ok "Configured GNOME Papers as default PDF viewer (plus Spacebar Sushi preview in Nautilus)"
        fi
    fi
fi

# --- 4. Deploy Terminal & Shell Configs --------------------------------------
if [[ "$INSTALL_SHELL" == "yes" ]]; then
    info "Deploying terminal & shell configs..."
    deploy_dir "fastfetch"
    deploy_dir "btop"
    deploy_file "$REPO_DIR/starship/starship.toml" "$CONFIG_DIR/starship.toml"
    # Deploy only config.fish so we don't wipe existing fish_variables or conf.d
    deploy_file "$REPO_DIR/fish/config.fish" "$CONFIG_DIR/fish/config.fish"
fi

# --- 5. Deploy GTK & Theming Configs -----------------------------------------
if [[ "$INSTALL_GTK" == "yes" ]]; then
    info "Deploying GTK & look-and-feel configs..."
    # Deploy only settings.ini inside gtk-3.0/gtk-4.0 to preserve user bookmarks
    deploy_file "$REPO_DIR/gtk-3.0/settings.ini" "$CONFIG_DIR/gtk-3.0/settings.ini"
    deploy_file "$REPO_DIR/gtk-4.0/settings.ini" "$CONFIG_DIR/gtk-4.0/settings.ini"
    deploy_dir "nwg-look"
    deploy_dir "xsettingsd"
    setup_gtk4_theme_links
fi

# --- 6. Wallpapers -----------------------------------------------------------
if [[ "$INSTALL_WALLPAPERS" == "yes" && -d "$REPO_DIR/wallpapers" ]]; then
    info "Copying wallpapers to ~/Pictures/Wallpapers/..."
    copied=0
    skipped=0
    for img in "$REPO_DIR/wallpapers/"*; do
        [[ -f "$img" ]] || continue
        base="$(basename "$img")"
        if [[ -e "$HOME/Pictures/Wallpapers/$base" ]]; then
            skipped=$((skipped + 1))
        else
            run_cmd cp -a "$img" "$HOME/Pictures/Wallpapers/$base"
            copied=$((copied + 1))
        fi
    done
    ok "Wallpapers ready in ~/Pictures/Wallpapers/ ($copied copied, $skipped already present)"
fi

# --- 7. Verify Hyprland Lua Config -------------------------------------------
if [[ "$DRY_RUN" -eq 0 && "$INSTALL_CORE" == "yes" ]] && command -v Hyprland >/dev/null 2>&1; then
    info "Verifying Hyprland Lua configuration..."
    if Hyprland --verify-config -c "$CONFIG_DIR/hypr/hyprland.lua" >/dev/null 2>&1; then
        ok "Hyprland --verify-config passed (hyprland.lua is valid!)"
    else
        warn "Hyprland --verify-config reported a warning or you are on Hyprland <0.55."
        warn "Note: Hyprland <0.55 will automatically fall back to ~/.config/hypr/hyprland.conf."
    fi
fi

# --- 8. Optional Fish Default Shell ------------------------------------------
if [[ "$INSTALL_SHELL" == "yes" && "$ASSUME_YES" -eq 0 ]] && command -v fish >/dev/null 2>&1; then
    FISH_BIN="$(command -v fish)"
    if [[ "${SHELL:-}" != "$FISH_BIN" ]]; then
        if ask_yes_no "Set fish ($FISH_BIN) as your default login shell?" "n"; then
            run_cmd chsh -s "$FISH_BIN"
            ok "Default shell updated to fish (takes effect on next login)"
        fi
    fi
fi

# --- Done --------------------------------------------------------------------
printf "\n%s============================================================%s\n" "$C_GREEN" "$C_RESET"
printf "%s  Installation complete!%s\n" "$C_GREEN" "$C_RESET"
printf "%s============================================================%s\n" "$C_GREEN" "$C_RESET"
if [[ "$BACKUP_USED" -eq 1 ]]; then
    printf "  • Backup saved to:  %s\n" "$BACKUP_DIR"
fi
cat <<'EOF'

Next steps:
  1. Check your monitor names with `hyprctl monitors` and adjust:
       ~/.config/hypr/conf/monitors.lua
  2. Log out and log back into Hyprland so `hyprland.lua` loads cleanly.
  3. Press `Super + W` to cycle wallpapers, tap `Super` for Rofi, `Super + T` for Kitty!
EOF
