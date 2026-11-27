if status is-interactive
    # Commands to run in interactive sessions can go here
end

if command -q starship
    starship init fish | source
end

function fish_greeting
    if command -q fastfetch
        fastfetch
    end

    # 1. The Greeting (Catppuccin Mocha Blue)
    set_color 89b4fa
    echo "Welcome $USER!"
    set_color normal

    # 2. Random Linux / Arch Puns
    set -l puns \
        "There's no place like ~" \
        "I'd tell you a UDP joke, but you might not get it." \
        "Linux is user friendly. It's just picky about its friends." \
        "sudo make me a sandwich." \
        "To err is human; to recurse, divine." \
        "One does not simply walk into the root directory." \
        "sudo -Sybau" \
        "This is arch btw" \
        "Don't forget to timeshift this time bro"

    # 3. Pick a random pun
    set -l chosen_pun $puns[(random 1 (count $puns))]

    # 4. Print the pun (Italic Overlay0)
    set_color -i 6c7086
    echo "$chosen_pun"
    set_color normal
end
