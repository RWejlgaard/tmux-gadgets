LIST_ENTER="go to it"
LIST_EMPTY="No pane has a connection."

items() {
    local pane host
    while read -r pane host; do
        printf '%s\t2\t%-32s %s\n' "$pane" "$host" "$(tmux display-message -p -t "$pane" '#{session_name}:#{window_index} #{window_name}')"
    done < <(list_connections)
}

on_choose() {
    go_to "$1"
}

list_menu
