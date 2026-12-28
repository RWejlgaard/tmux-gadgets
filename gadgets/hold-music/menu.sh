page() {
    local time name number=0
    while read -r time name; do
        number=$((number + 1))
        [ "$number" -eq 1 ] && printf '%s\n\n' "$(pick $((SECONDS / 2)) "${LYRICS[@]}")"
        printf 'You are number %s in the queue. %s has been\nbusy for %s.\n' "$number" "$name" "$(long_duration "$time")"
    done < <(list_waiting | head -n 3)
    [ "$number" -gt 0 ] || { echo "Nobody keeps you waiting."; return; }
    printf '\n%sFor other options, press Ctrl-C.%s\n' "$DIM" "$RESET"
}

show_page
