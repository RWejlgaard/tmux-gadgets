page() {
    local shells count i pid tty name
    shells=$(root_shells)
    count=$(printf '%s' "$shells" | grep -c .)
    [ "$count" -gt 4 ] && count=4
    for ((i = 4; i >= 0; i--)); do
        if [ "$i" -eq "$count" ]; then printf '%s %-10s %s <\n' "$REV" "${LEVELS[$i]}" "$RESET"
        else printf '%s %-10s %s\n' "$DIM" "${LEVELS[$i]}" "$RESET"; fi
    done
    echo
    [ -n "$shells" ] || { echo "No root shells. Carry on."; return; }
    while read -r pid tty name; do
        printf '%-8s on %-10s process %s\n' "$name" "$tty" "$pid"
    done <<< "$shells" | head -n 6
}

show_page
