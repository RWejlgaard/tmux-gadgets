LIST_ENTER="go there"

# The top floor is at the top
items() {
    local floor id active name
    while read -r floor id active name; do
        printf '%s\t%s\t[%2s]  %s\n' "$id" "$([ "$active" = 1 ] && echo 3)" "$floor" "$name"
    done < <(tmux list-windows -F '#{window_index} #{window_id} #{window_active} #{window_name}' | sort -rn)
}

on_choose() {
    tmux select-window -t "$1"
    exit 0
}

list_menu
