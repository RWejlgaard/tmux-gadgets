clock_of() {
    if [ "$OS" = Darwin ]; then date -r "$1" +%H:%M; else date -d "@$1" +%H:%M; fi
}

draw() {
    local start end midnight previous="" bar rows=0
    midnight=$(epoch "$(date +%Y-%m-%d)")
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    while read -r start end; do
        [ "$end" -ge "$midnight" ] && [ "$rows" -lt $((ROWS - 5)) ] || break
        rows=$((rows + 1))
        [ -n "$previous" ] && printf '  %s                %s break%s\n' "$DIM" "$(long_duration $((previous - end)))" "$RESET"
        printf -v bar '%*s' "$(((end - start) / 900 > 20 ? 20 : (end - start) / 900 + 1))" ""
        printf '  %s to %s  %s %s\n' "$(clock_of "$start")" "$(clock_of "$end")" "${bar// /█}" "$(long_duration $((end - start)))"
        previous=$start
    done 2>/dev/null < "$(state_file)"
    [ "$rows" -gt 0 ] || printf '  Nothing yet today.\n'
}

ui_loop
