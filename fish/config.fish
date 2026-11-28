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

if test -f "$HOME/.config/fastfetch/strawhats/greet.fish"
    source "$HOME/.config/fastfetch/strawhats/greet.fish"
end

function crew --description "Summon next or named Straw Hat Pirate (e.g. crew zoro, crew list)"
    strawhat_greet $argv
end

function fish_greeting
    if set -q ANTIGRAVITY_RESOLVING_ENVIRONMENT; or set -q VSCODE_RESOLVING_ENVIRONMENT
        return
    end

    if functions -q strawhat_greet
        strawhat_greet
    else if command -q fastfetch
        fastfetch
    end
end
