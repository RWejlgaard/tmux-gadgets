. "$ROOT/lib/fun.sh"

NAME="Garden"
LABEL="GARDEN:"
CATEGORY="Fun"
ABOUT="A plant for each of your repositories. The ones you neglect go to seed."
MENU="Which plant is which, and go there"
MENU_SIZE=70x20
NEEDS="git"
SETTINGS=(
    "folders|Folders to look in|text|~"
    "depth|How many folders deep|number|3"
    "max|Most plants on the status bar|number|12"
)

# Prints "<time of the last commit> <tab> <folder>", the newest first
list_plants() {
    local repo time
    find_repos | while IFS= read -r repo; do
        time=$(git -C "$repo" log -1 --all --format=%ct 2>/dev/null)
        [ -n "$time" ] && printf '%s\t%s\n' "$time" "$repo"
    done | sort -rn
}

plants() {
    cached 1800 list_plants "$(setting folders)" "$(setting depth)"
}

# plant <time>: sets shape, tint and text for one of that age
plant() {
    local days=$((($(date +%s) - $1) / 86400))
    if [ "$days" -lt 3 ]; then shape="♣" tint=2 text="in bloom"
    elif [ "$days" -lt 14 ]; then shape="*" tint=3 text="doing fine"
    elif [ "$days" -lt 60 ]; then shape="," tint=8 text="needs water"
    else shape="." tint=8 text="gone to seed"; fi
}

gadget_status() {
    local time out="" shape tint text
    has git || return
    while IFS=$'\t' read -r time _; do
        plant "$time"
        out+=$(paint "colour$tint" "$shape")
    done < <(plants | head -n "$(setting max)")
    [ -n "$out" ] && printf '%s\n' "$out"
}
