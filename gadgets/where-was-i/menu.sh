LIST_ENTER="go to it"
LIST_EMPTY="You haven't been away yet."

items() {
    local back last pane text now
    now=$(date +%s)
    while read -r back last pane text; do
        printf '%s %s\t3\t%-5s ago  %-36s away for %s\n' "$pane" "$back" "$(duration $((now - last)))" "${text:0:36}" "$(duration $((back - last)))"
    done 2>/dev/null < "$(state_file before)"
}

on_choose() {
    if tmux list-panes -a -F '#{pane_id}' | grep -qx -- "${1%% *}"; then go_to "${1%% *}"; fi
    NOTICE="It's closed now."
}

list_menu
