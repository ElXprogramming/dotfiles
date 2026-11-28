# =============================================================================
# Straw Hat Pirate Crew Animated Terminal Greeter (Pure Fish + Fastfetch + Kitty)
# Cycles through all 10 Straw Hat Pirates every time you open Kitty or run `fish`
# =============================================================================

function strawhat_greet --description "Show next or named animated Straw Hat Pirate"
    set -l crew_dir "$HOME/.config/fastfetch/strawhats"
    set -l cache_file "$HOME/.cache/strawhat_crew_index"
    set -l greet_user "$USER"
    if set -q STRAWHAT_GREET_USER; and test -n "$STRAWHAT_GREET_USER"
        set greet_user "$STRAWHAT_GREET_USER"
    end

    # Parallel 1-indexed arrays for all 10 Straw Hat Pirates
    set -l keys    luffy zoro nami usopp sanji chopper robin franky brook jinbe
    set -l names   "Monkey D. Luffy" "Roronoa Zoro" "Nami" "Usopp" "Vinsmoke Sanji" "Tony Tony Chopper" "Nico Robin" "Franky" "Brook" "Jinbe"
    set -l roles   "Captain" "Swordsman" "Navigator" "Sniper" "Cook" "Doctor" "Archaeologist" "Shipwright" "Musician" "Helmsman"
    set -l fcols   red green yellow yellow blue magenta magenta cyan blue cyan
    set -l hexes   f38ba8 a6e3a1 fab387 f9e2af 89b4fa f5c2e7 cba6f7 89dceb b4befe 74c7ec
    set -l quotes \
        "I'm gonna be King of the Root Directory!" \
        "Wait... how did I end up in /etc again?" \
        "Every megabyte of RAM costs Berries, you know!" \
        "I have 8,000 shell scripts waiting behind this prompt!" \
        "Serving hot compiled binaries — fresh off the kernel." \
        "Baka! Calling my dotfiles clean doesn't make me happy~" \
        "Let's uncover the ancient history in git log..." \
        "OW! This Arch setup is looking SUUUUPER!! ★" \
        "Yohohoho! My packages are bare-bones — because I'm a skeleton!" \
        "Steady at the helm — navigating Wayland waters smoothly."

    set -l total (count $keys)
    set -l arg (string lower -- "$argv[1]")
    set -l idx 0

    switch "$arg"
        case list --list -l
            echo "Straw Hat Crew (summon any with: crew <name>):"
            for i in (seq 1 $total)
                set_color -o $hexes[$i]
                printf "  %-8s " $keys[$i]
                set_color normal
                printf "%s (%s)\n" "$names[$i]" "$roles[$i]"
            end
            return 0
        case random --random -r
            set idx (random 1 $total)
        case "" next
            mkdir -p (dirname "$cache_file")
            set -l last 0
            if test -f "$cache_file"
                set -l raw (string trim -- (cat "$cache_file" 2>/dev/null))
                if string match -qr '^[0-9]+$' -- "$raw"
                    set last $raw
                end
            end
            set idx (math "($last % $total) + 1")
            echo $idx > "$cache_file"
        case "*"
            for i in (seq 1 $total)
                if test "$keys[$i]" = "$arg"
                    set idx $i
                    break
                end
            end
            if test $idx -eq 0
                echo "Unknown crew member: '$arg'. Try: crew list" >&2
                return 1
            end
    end

    set -l key   $keys[$idx]
    set -l name  $names[$idx]
    set -l role  $roles[$idx]
    set -l fcol  $fcols[$idx]
    set -l hex   $hexes[$idx]
    set -l quote $quotes[$idx]

    set -l gif_path  "$crew_dir/$key.gif"
    set -l ansi_path "$crew_dir/$key.ansi"

    if command -q fastfetch
        if set -q KITTY_WINDOW_ID; and test -f "$gif_path"
            fastfetch \
                --logo-type kitty-icat \
                --logo "$gif_path" \
                --logo-width 24 \
                --logo-height 12 \
                --logo-padding-left 1 \
                --logo-padding-right 3 \
                --color-keys "$fcol"
        else if test -f "$ansi_path"
            fastfetch \
                --logo-type file-raw \
                --logo "$ansi_path" \
                --logo-padding-left 1 \
                --logo-padding-right 3 \
                --color-keys "$fcol"
        else
            fastfetch --color-keys "$fcol"
        end
    end

    # Crew-themed greeting header & signature quote
    set_color -o $hex
    printf "Welcome %s!" "$greet_user"
    set_color normal
    set_color 6c7086
    printf "  ·  "
    set_color -o $hex
    printf "%s" "$name"
    set_color normal
    set_color 9399b2
    printf " (%s)\n" "$role"
    set_color -i 9399b2
    printf "%s\n" "$quote"
    set_color normal
end
