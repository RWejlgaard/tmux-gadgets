LIST_ENTER="go to it"
FOOTER="z zoom out   q close"
LIST_EMPTY="You see all panes."

items() {
    local pane program folder tilde="~"
    while read -r pane program folder; do
        printf '%s\t3\t%-20s %s\n' "$pane" "$program" "${folder/#"$HOME"/$tilde}"
    done < <(list_hidden)
}

zoom_out() {
    [ "$(tmux display-message -p '#{window_zoomed_flag}')" = 1 ] && tmux resize-pane -Z -t "$(current_pane '#{pane_id}')"
}

on_choose() {
    zoom_out
    tmux select-pane -t "$1"
    exit 0
}

on_item() {
    [ "$1" = z ] && { zoom_out; exit 0; }
}

list_menu
