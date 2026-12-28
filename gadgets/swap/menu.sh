GRAPH_UNIT="M"
GRAPH_ZOOM=100

details() {
    local used total
    read -r used total < <(read_swap)
    [ -z "$total" ] && { printf '  This computer has no swap.\n'; return; }
    printf '  %s of %s in use\n\n' "$(human $((used * 1048576)))" "$(human $((total * 1048576)))"
    # Added up by name. Processes can stop while this reads them.
    cat /proc/[0-9]*/status 2>/dev/null | awk '
        /^Name:/ { name = $2 }
        /^VmSwap:/ && $2 > 0 { sum[name] += $2 }
        END { for (name in sum) printf "%d\t%s\n", sum[name], name }' | sort -rn | head -n 8 |
        awk -F'\t' '{ printf "  %6.0fM  %s\n", $1 / 1024, $2 }'
}

graph_menu
