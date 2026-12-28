draw() {
    local length
    length=$(call_length)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    [ -n "$length" ] || { printf '  You are not in a call.\n'; return; }
    printf '  %sTook%s        %d:%02d of %s minutes\n' "$DIM" "$RESET" $((length / 60)) $((length % 60)) "$(setting planned)"
    printf '  %sPeople%s      %s, at %s%s an hour\n\n' "$DIM" "$RESET" "$(setting people)" "$(setting currency)" "$(setting rate)"
    printf '  %s%s%s%s so far\n' "$BOLD" "$(setting currency)" "$(awk -v s="$length" -v p="$(setting people)" -v r="$(setting rate)" 'BEGIN { printf "%.2f", s / 3600 * p * r }')" "$RESET"
}

REFRESH=1
ui_loop
