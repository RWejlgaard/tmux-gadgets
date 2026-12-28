GRAPH_UNIT=""
GRAPH_ZOOM=500

details() {
    local speed name
    while read -r speed name; do
        printf '  %-36s %6s rpm\n' "${name:0:36}" "$speed"
    done < <(list_fans) | head -n "$1"
}

graph_menu
