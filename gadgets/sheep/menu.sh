TOTAL=$(count_sheep)

draw() {
    local step=$((SECONDS % 4)) count=$((SECONDS / 4 + 1)) sheep=',@@@o' legs=' || |' fence='|=|=|'
    [ "$count" -gt "$TOTAL" ] && count=$TOTAL
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    # Over the fence and on
    case "$step" in
        0) printf '\n\n   %s\n   %-19s%s\n' "$sheep" "$legs" "$fence" ;;
        1) printf '%15s%s\n%15s%s\n\n%22s%s\n' "" "$sheep" "" "$legs" "" "$fence" ;;
        2) printf '%24s%s\n%24s%s\n\n%22s%s\n' "" "$sheep" "" "$legs" "" "$fence" ;;
        3) printf '\n\n%33s%s\n%22s%s      %s\n' "" "$sheep" "" "$fence" "$legs" ;;
    esac
    printf '\n  %s sheep of %s. %s\n' "$count" "$TOTAL" "$([ "$count" -gt 10 ] && echo "Are you still awake?")"
}

REFRESH=1
ui_loop
