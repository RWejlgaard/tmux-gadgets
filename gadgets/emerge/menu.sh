draw() {
    printf '\n  %sIn progress%s\n' "$BOLD" "$RESET"
    if ! pgrep -x emerge >/dev/null; then
        printf '\n  Nothing is being merged.\n'
    elif command -v genlop >/dev/null 2>&1; then
        genlop -n -c 2>&1 | sed 's/^/ /'
    else
        printf '\n  Install app-portage/genlop to see the time left.\n'
    fi
    printf '\n  %sRecently finished%s\n\n' "$BOLD" "$RESET"
    tail -n 5000 /var/log/emerge.log 2>/dev/null | awk '
        $2 == ">>>" && $3 == "emerge" { t = $1; sub(/:/, "", t); start[$7] = t }
        $2 == ":::" && $3 == "completed" && ($8 in start) {
            t = $1; sub(/:/, "", t)
            s = t - start[$8]
            printf "  %3dm %02ds  %s\n", s / 60, s % 60, $8
        }' | tail -n $((ROWS > 16 ? ROWS - 11 : 5))
}

ui_loop
