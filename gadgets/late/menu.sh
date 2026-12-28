draw() {
    local late="" left=""
    read -r late left < <(bedtime)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if [ -z "$late" ]; then
        printf '  You can stay up until %s.\n' "$(setting bedtime)"
        return
    fi
    printf '  You wanted to be in bed %s ago.\n' "$(long_duration $((late * 60)))"
    printf '  If you sleep now, you get %s%s%s.\n' "$BOLD" "$(long_duration $((left * 60)))" "$RESET"
    [ "$left" -lt 300 ] && printf '\n  Whatever it is, it can wait until tomorrow.\n'
}

ui_loop
