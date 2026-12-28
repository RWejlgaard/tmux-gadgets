LIST_ENTER="paste"
FOOTER="x remove   q close"
LIST_EMPTY="You haven't copied anything in tmux."

items() {
    local name size time
    while read -r name size time; do
        printf '%s\t\t%-4s ago %6s  %s\n' "$name" "$(duration $(($(date +%s) - time)))" "$(human "$size")" "$(preview "$name" $((COLS - 26)))"
    done < <(tmux list-buffers -F '#{buffer_name} #{buffer_size} #{buffer_created}' 2>/dev/null | head -n 50)
}

on_choose() {
    tmux paste-buffer -p -b "$1" -t "$(current_pane '#{pane_id}')"
    exit 0
}

on_item() {
    [ "$1" = x ] && [ -n "$2" ] && tmux delete-buffer -b "$2"
}

list_menu
