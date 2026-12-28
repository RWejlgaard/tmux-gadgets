FOOTER="p pay   q close"

page() {
    local count name rent currency total=0 day
    rent=$(setting rent) currency=$(setting currency)
    while read -r count name; do
        total=$((total + count * rent))
        printf '%-24s %3s x %-6s %8s\n' "${name:0:24}" "$count" "$currency$rent" "$currency$((count * rent))"
    done < <(list_tenants | head -n $((ROWS - 10)))
    printf '%45s\n%-36s %8s\n\n' "--------" "Total for today" "$currency$total"
    if paid; then echo "Paid. See you tomorrow."; return; fi
    day=$(number_for "$(date +%Y-%m-%d)")
    pick "$day" "No pets. No servers after ten." "The heating is broken. That's your processor." "Empty panes are charged as well." "The deposit was for the scrollback."
}

on_key() {
    [ "$1" = p ] && date +%Y-%m-%d | save_state
}

show_page
