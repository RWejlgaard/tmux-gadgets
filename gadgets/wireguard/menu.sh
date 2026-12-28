LIST_ENTER="turn on or off"
LIST_EMPTY="There are no tunnels."

items() {
    local state from name
    while read -r state from name; do
        printf '%s %s %s\t%s\t%-36s %s\n' "$state" "$from" "$name" "$([ "$state" = up ] && echo 2 || echo 8)" "$name" "$state"
    done < <(list_tunnels)
}

on_choose() {
    local state from name
    read -r state from name <<< "$1"
    case "$from:$state" in
        nm:up) act "Turning $name off..." nmcli connection down id "$name" ;;
        nm:down) act "Turning $name on..." nmcli connection up id "$name" ;;
        macos:up) act "Turning $name off..." scutil --nc stop "$name" ;;
        macos:down) act "Turning $name on..." scutil --nc start "$name" ;;
        wg:up) in_window_wait "$name" "$(root_tool)" wg-quick down "$name" ;;
    esac
}

list_menu
