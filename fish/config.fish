# Skip interactive prompt and greeting when IDE environment resolution runs
if set -q ANTIGRAVITY_RESOLVING_ENVIRONMENT; or set -q VSCODE_RESOLVING_ENVIRONMENT
    exit 0
end

if status is-interactive
    # Cached starship init for fast terminal startup
    if command -q starship
        set -l starship_cache "$HOME/.cache/starship/init.fish"
        set -l starship_bin (command -v starship)
        if not test -f "$starship_cache"; or test "$starship_bin" -nt "$starship_cache"
            mkdir -p "$HOME/.cache/starship"
            starship init fish --print-full-init > "$starship_cache"
        end
        source "$starship_cache"
    end
end

function fish_greeting
    if set -q ANTIGRAVITY_RESOLVING_ENVIRONMENT; or set -q VSCODE_RESOLVING_ENVIRONMENT
        return
    end

    if command -q fastfetch
        if set -q KITTY_WINDOW_ID
            fastfetch
        else if test -f "$HOME/.config/fastfetch/zoro_ansi.txt"
            fastfetch --logo-type file-raw --logo "$HOME/.config/fastfetch/zoro_ansi.txt" --logo-padding-left 1 --logo-padding-right 3
        else
            fastfetch
        end
    end

    # 1. The Greeting (Zoro Emerald Green)
    set_color a6e3a1
    echo "Welcome $USER!"
    set_color normal

    # 2. Random Linux / Arch / One Piece Puns
    set -l puns \
        "There's no place like ~" \
        "I'd tell you a UDP joke, but you might not get it." \
        "Linux is user friendly. It's just picky about its friends." \
        "sudo make me a sandwich." \
        "To err is human; to recurse, divine." \
        "One does not simply walk into the root directory." \
        "sudo -Sybau" \
        "This is arch btw" \
        "Don't forget to timeshift this time bro" \
        "Wait... how did Zoro end up in /etc?"

    # 3. Pick a random pun
    set -l chosen_pun $puns[(random 1 (count $puns))]

    # 4. Print the pun (Italic Overlay0)
    set_color -i 6c7086
    echo "$chosen_pun"
    set_color normal
end
