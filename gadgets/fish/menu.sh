LIST_ENTER="switch to it"
FOOTER="x end the session   q close"

header() {
    local row i width=$((COLS - 6)) line x
    for ((row = 0; row < 4; row++)); do
        printf -v line '%*s' "$width" ""
        x=$(((SECONDS * (row + 1) + row * 13) % (width - 4)))
        [ $((row % 2)) -eq 1 ] && x=$((width - 4 - x)) && i="<><" || i="><>"
        line="${line:0:$x}$i${line:$((x + 3))}"
        printf '  %s\n' "$(coloured $((39 - row)) "$line")"
    done
    printf '  %s' "$(coloured 180 "$(printf '%*s' "$width" "" | tr ' ' '.')")"
}

items() {
    local time attached name
    while read -r time attached name; do
        if [ "$time" != - ]; then printf 'gone %s\t8\tx_x  %s\n' "$name" "$name"
        else printf 'session %s\t%s\t><>  %s\n' "$name" "$([ "$attached" = 1 ] && echo 6)" "$name"; fi
    done < <(list_fish)
}

on_choose() {
    case "$1" in
        session*) go_to "=${1#session }:" ;;
        *) NOTICE="It has gone to a better place." ;;
    esac
}

on_item() {
    [ "$1" = x ] && [[ "$2" = 'session '* ]] || return
    confirm "End ${2#session } and everything in it?" && act "Ending..." tmux kill-session -t "=${2#session }"
}

REFRESH=1
list_menu
