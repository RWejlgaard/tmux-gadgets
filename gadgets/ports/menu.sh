LIST_ENTER="open in browser"
FOOTER="x stop   q close"
LIST_EMPTY="Nothing is listening."

items() {
    local port pid address name colour
    while read -r port pid address name; do
        colour=2
        [ "$pid" = - ] && pid="" name="(another user)" colour=8
        printf '%s %s %s\t%s\t%-6s %-22s %-8s %s\n' "$port" "${pid:--}" "$name" "$colour" \
            "$port" "${name:0:22}" "$pid" "${address//_/ }"
    done < <(list_ports)
}

on_choose() {
    open_url "http://localhost:${1%% *}"
}

on_item() {
    local port pid name
    read -r port pid name <<< "$2"
    [ "$1" = x ] && [ -n "$port" ] || return
    if [ "$pid" = - ]; then
        NOTICE="It belongs to another user."
    elif confirm "Stop $name, which listens on port $port?"; then
        act "Stopping $name..." kill "$pid" && sleep 0.3
    fi
}

list_menu
