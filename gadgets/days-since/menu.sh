FOOTER="x it happened again   q close"

page() {
    local days longest text
    read -r days longest < <(days_since)
    text=$(setting what)
    coloured 2 '┌──────────────────────────────────────────┐'; echo
    coloured 2 "$(printf '│ %-40s │' '              SAFETY  FIRST')"; echo
    coloured 2 '├──────────────────────────────────────────┤'; echo
    printf '\n%s%*s%s\n' "$BOLD" 23 "$days" "$RESET"
    printf '%*s\n' $((22 + (${#text} + 11) / 2)) "days since ${text:0:28}"
    printf '\n%s%*s%s\n' "$DIM" 27 "The record is $longest" "$RESET"
    coloured 2 '└──────────────────────────────────────────┘'; echo
}

on_key() {
    local longest
    [ "$1" = x ] && confirm "Start over?" || return
    read -r _ longest < <(days_since)
    echo "$(date +%Y-%m-%d) $longest" | save_state
}

show_page
