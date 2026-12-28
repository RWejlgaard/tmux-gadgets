FOOTER="Enter crack it   q close"
was_open=""
opened && was_open=1

page() {
    local day
    if ! opened; then
        coloured 180 '     ______'; echo; coloured 180 '   /        \'; echo; coloured 180 '  (    __    )'; echo; coloured 180 '   \__/  \__/'; echo
        return
    fi
    day=$(number_for "$(date +%Y-%m-%d)")
    coloured 180 '     ___       ___'; echo; coloured 180 '   /    /     \    \'; echo; coloured 180 '  (___ /       \ ___)'; echo
    printf '\n%s%s%s\n\n' "$BOLD" "$(today_fortune)" "$RESET"
    printf '%sLucky numbers %s %s %s%s' "$DIM" $((day % 49 + 1)) $((day / 49 % 49 + 1)) $((day / 2401 % 49 + 1)) "$RESET"
    [ -n "$was_open" ] && printf '%s   The next one is there tomorrow.%s' "$DIM" "$RESET"
    echo
}

on_key() {
    case "$1" in Enter|Space) date +%Y-%m-%d | save_state ;; esac
}

show_page
