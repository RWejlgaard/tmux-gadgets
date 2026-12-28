GRAPH_UNIT="K"
GRAPH_ZOOM=100
GRAPH_COLOUR=4

details() {
    local device received sent
    printf '  %s%-18s %10s %10s%s\n' "$DIM" "Since it came up" "Received" "Sent" "$RESET"
    while read -r device received sent; do
        printf '  %-18s %10s %10s\n' "${device:0:18}" "$(human "$received")" "$(human "$sent")"
    done < <(list_devices)
}

graph_menu
