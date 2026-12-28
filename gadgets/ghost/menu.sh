page() {
    local time name any=""
    coloured 250 '     .-.'; echo; coloured 250 '    (o o)'; echo; coloured 250 '    | O \'; echo; coloured 250 '     \   \'; echo; coloured 250 "      \`~~~'"; echo; echo
    while read -r time name; do
        any=1
        printf 'Here lies %-16s %s%s ago%s\n' "$name" "$DIM" "$(duration $(($(date +%s) - time)))" "$RESET"
    done < <(list_ghosts | head -n $((ROWS - 10)))
    [ -n "$any" ] || echo "Nobody. Yet."
}

show_page
