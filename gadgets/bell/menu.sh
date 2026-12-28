LIST_ENTER="go to it"
FOOTER="w watch for output   q close"

items() {
    local id bell output watched place name colour what
    while read -r id bell output watched place name; do
        colour="" what=""
        [ "$watched" = 1 ] && colour=8 what="watched"
        [ "$output" = 1 ] && colour=3 what="new output"
        [ "$bell" = 1 ] && colour=1 what="bell"
        printf '%s\t%s\t%-16s %-28s %s\n' "$id" "$colour" "$place" "$name" "$what"
    done < <(tmux list-windows -a -F '#{window_id} #{window_bell_flag} #{window_activity_flag} #{monitor-activity} #{session_name}:#{window_index} #{window_name}')
}

on_choose() {
    go_to "$1"
}

on_item() {
    [ "$1" = w ] && [ -n "$2" ] || return
    if [ "$(tmux display-message -p -t "$2" '#{monitor-activity}')" = 1 ]; then
        tmux set-option -wu -t "$2" monitor-activity
    else
        tmux set-option -w -t "$2" monitor-activity on
    fi
}

list_menu
