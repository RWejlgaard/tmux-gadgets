FOOTER="a accept   d decline   q close"

page() {
    local day i date="" answer=""
    day=$(number_for "terms $(date +%Y-%m-%d)")
    printf 'Version %s\n\n' "$(date +%Y.%m.%d)"
    for ((i = 0; i < 6; i++)); do
        printf '%s. %s\n' $((i + 1)) "$(pick $((day + i * 5)) "${CLAUSES[@]}")"
    done
    { read -r date answer < "$(state_file)"; } 2>/dev/null
    [ "$date" = "$(date +%Y-%m-%d)" ] || answer=""
    case "$answer" in
        accepted) printf '\nThank you. New terms are ready tomorrow.\n' ;;
        declined) printf '\nYou have declined. Nothing happens, but it stays on your record.\n' ;;
        *) printf '\nDo you accept?\n' ;;
    esac
}

on_key() {
    case "$1" in
        a) echo "$(date +%Y-%m-%d) accepted" | save_state ;;
        d) echo "$(date +%Y-%m-%d) declined" | save_state ;;
    esac
}

show_page
