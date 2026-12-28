LIST_ENTER="open a window there"
LIST_EMPTY="Nothing grows here."
LIST_CHECK=list_plants

items() {
    local time repo shape tint text tilde="~"
    while IFS=$'\t' read -r time repo; do
        plant "$time"
        printf '%s\t%s\t%s  %-14s %-5s %s\n' "$repo" "$tint" "$shape" "$text" "$(duration $(($(date +%s) - time)))" "${repo/#"$HOME"/$tilde}"
    done < <(plants)
}

on_choose() {
    open_window_in "$1"
}

list_menu
