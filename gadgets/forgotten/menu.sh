LIST_ENTER="go to it"
FOOTER="x close it   q close"
LIST_EMPTY="No window was left alone for that long."

items() {
    local id age place program name
    while read -r id age place program name; do
        printf '%s\t3\t%-6s %-16s %-16s %s\n' "$id" "$(duration "$age")" "$place" "$program" "$name"
    done < <(list_forgotten)
}

on_choose() {
    go_to "$1"
}

on_item() {
    local name
    [ "$1" = x ] && [ -n "$2" ] || return
    name=$(tmux display-message -p -t "$2" '#{window_name}, with #{window_panes} pane(s) running #{pane_current_command}')
    confirm "Close $name?" && act "Closing..." tmux kill-window -t "$2"
}

list_menu
