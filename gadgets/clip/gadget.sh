. "$ROOT/lib/system.sh"

NAME="Clipboard"
LABEL="CLIP:"
CATEGORY="Tmux"
ABOUT="What you're about to paste from tmux. Something that looks like a password stays hidden."
MENU="Everything you've copied, and paste it"
MENU_SIZE=80x20
SETTINGS=(
    "length|Longest text|number|24"
)

# is_secret <text>: one long word with letters, capitals and digits, that isn't a path
is_secret() {
    [[ "$1" =~ ^[^[:space:]/]{10,}$ ]] && [[ "$1" = *[[:lower:]]* ]] && [[ "$1" = *[[:upper:]]* ]] && [[ "$1" = *[0-9]* ]]
}

# preview <name of a buffer> <length>
preview() {
    local text=""
    text=$(tmux show-buffer -b "$1" 2>/dev/null | head -c 2000 | tr '\n\t' '  ' | sed 's/^ *//; s/ *$//')
    if is_secret "$text"; then text="(hidden)"
    elif [ "${#text}" -gt "$2" ]; then text="\"${text:0:$(($2 - 1))}…\""
    else text="\"$text\""; fi
    plain "$text"
}

gadget_status() {
    local name
    name=$(tmux list-buffers -F '#{buffer_name}' 2>/dev/null | head -n 1)
    [ -n "$name" ] && preview "$name" "$(setting length)"
}
