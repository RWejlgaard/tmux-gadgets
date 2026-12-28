page() {
    local mm lines=0
    mm=$(distance)
    { read -r lines < "$(state_file)"; } 2>/dev/null
    printf '%s%s%s, or %s lines\n\n' "$BOLD" "$(metres "$mm")" "$RESET" "$(thousands "${lines:-0}")"
    awk -v m=$((mm / 1000)) '
        BEGIN { FS = "|" }
        { printf "%-28s %.1f%s\n", $2, (m / $1 >= 0.1 ? m / $1 : m / $1 * 100), (m / $1 >= 0.1 ? " times" : " %") }' <<'LIST'
105|A football pitch
330|The Eiffel Tower
8849|Mount Everest
42195|A marathon
384400000|The way to the moon
LIST
}

show_page
