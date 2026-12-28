GRAPH_UNIT="ms"
GRAPH_ZOOM=20

compare() {
    local server
    for server in 1.1.1.1 8.8.8.8 9.9.9.9; do
        echo "$server $(look_up "$1" "$server")"
    done
}

# line <name> <time>
line() {
    local text="$2 ms"
    [ "$2" = - ] && text="${ESC}[31mno answer$RESET"
    [ -z "$2" ] && text="measuring..."
    printf '  %-28s %s\n' "$1" "$text"
}

details() {
    local server time
    line "Your own" "$(cached "$(setting every)" look_up_and_record "$(setting name)")"
    has dig || has drill || return
    while read -r server time; do
        line "$server" "$time"
    done < <(cached 30 compare "$(setting name)")
}

graph_menu
