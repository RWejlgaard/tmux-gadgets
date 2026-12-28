LIST_ENTER="approve"
FOOTER="a approve all   x stop   q close"
LIST_EMPTY="No new ports."

items() {
    local port pid address name
    while read -r port pid address name; do
        [ "$name" = - ] && name="(another user)"
        printf '%s %s %s %s\t1\t%-6s %-24s %s\n' "$port" "$address" "$pid" "$name" "$port" "${name:0:24}" "${address//_/ }"
    done < <(list_new)
}

# approve: adds "<port> <address>" lines to the known ones
approve() {
    { cat "$(state_file)"; cat; } 2>/dev/null | sort -u | save_state
}

on_choose() {
    local port address
    read -r port address _ <<< "$1"
    echo "$port $address" | approve
}

on_item() {
    local port pid name
    case "$1" in
        a) list_new | awk '{ print $1, $3 }' | approve ;;
        x)
            read -r port _ pid name <<< "$2"
            [ -n "$port" ] || return
            if [ "$pid" = - ]; then
                NOTICE="It belongs to another user."
            elif confirm "Stop $name, which listens on port $port?"; then
                act "Stopping $name..." kill "$pid" && sleep 0.3
            fi
            ;;
    esac
}

list_menu
