LIST_ENTER="turn it off"
LIST_EMPTY="You're only typing in one pane."

items() {
    local pane program folder tilde="~"
    while read -r pane program folder; do
        printf '%s\t1\t%-20s %s\n' "$pane" "$program" "${folder/#"$HOME"/$tilde}"
    done < <(list_synchronized)
}

on_choose() {
    local pane
    # It can be set for each pane as well
    tmux list-panes -F '#{pane_id}' | while read -r pane; do tmux set-option -pu -t "$pane" synchronize-panes; done
    tmux set-option -w synchronize-panes off
}

list_menu
