draw() {
    local text
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    text=$(ups_details)
    [ -n "$text" ] || { printf '  No UPS was found.\n'; return; }
    printf '%s\n' "$text" | grep -E '^(ups\.(status|load|mfr|model)|battery\.(charge|runtime)|input\.voltage|STATUS|MODEL|LOADPCT|BCHARGE|TIMELEFT|LINEV|LASTXFER| *-|Now)' | tr -d '\t' | cut -c 1-$((COLS - 4)) | sed 's/^/  /'
}

ui_loop
