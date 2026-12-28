GRAPH_UNIT="ms"
GRAPH_ZOOM=20

router() {
    if [ "$OS" = "Darwin" ]; then
        route -n get default 2>/dev/null | awk '/gateway:/{ print $2; exit }'
    else
        ip route show default 2>/dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "via") { print $(i + 1); exit } }'
    fi
}

measure_router() {
    local address
    address=$(router)
    [ -n "$address" ] && echo "$address $(measure "$address")"
}

# line <name> <host> <average> <lost>
line() {
    local result="$3 ms"
    [ "$3" = - ] && result="no answer"
    [ -z "$3" ] && result="measuring..."
    printf '  %s%-10s%s %-28s %-14s' "$DIM" "$1" "$RESET" "${2:0:28}" "$result"
    [ "${4:-0}" -gt 0 ] && printf '%s[31m%d%% lost%s' "$ESC" "$4" "$RESET"
    printf '\n'
}

details() {
    local address average lost
    read -r average lost < <(cached "$(setting every)" measure_and_record "$(setting host)")
    line Host "$(setting host)" "$average" "$lost"
    read -r address average lost < <(cached 10 measure_router)
    # If this one is slow too, the problem is close to home
    [ -n "$address" ] && line Router "$address" "$average" "$lost"
}

graph_menu
