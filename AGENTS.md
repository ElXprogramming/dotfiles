# Project Rules — Arch Linux & Hyprland (Lua) Dotfiles

## Auto-Verify, Commit & Push to GitHub

Whenever any configuration, script, installer, or documentation file in `~/dotfiles` is modified:

1. **Sanitize Before Staging:**
   - Never commit hardcoded absolute home directory paths (use `~/` or `$HOME` instead).
   - Never commit secrets, tokens, PDFs, personal files, backup files (`*.save`, `*.broken`, `*.backup*`), `gtk-3.0/bookmarks`, or `fish/fish_variables`.
   - Keep `~/.config/hypr/` and `~/convert_to_lua/hypr/` aligned when editing Hyprland Lua configs.

2. **Validate Before Committing:**
   - Lua files: run `luac -p` on changed `.lua` files and `Hyprland --verify-config -c ~/dotfiles/hypr/hyprland.lua` (plus `hyprctl reload` & `hyprctl configerrors` if `~/.config/hypr/` was updated).
   - Shell scripts (`install.sh`, `hypr/scripts/*.sh`, `rofi/**/*.sh`): run `bash -n`.
   - Confirm no hardcoded absolute home paths were introduced.

3. **Auto-Commit & Push Automatically:**
   - Stage only intended changes inside `~/dotfiles`, commit with a clear Conventional Commit message (`feat(...)`, `fix(...)`, `docs(...)`, `chore(...)`), and push immediately to `origin main` (`https://github.com/ElXprogramming/dotfiles`) without waiting to be asked.
   - Report the commit hash and clickable repository link in your final response.
