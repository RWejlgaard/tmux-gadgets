LIST_ENTER=""

items() {
    local entry id name what date
    for entry in "${TROPHIES[@]}"; do
        IFS='|' read -r id name what <<< "$entry"
        date=$(awk -v id="$id" '$1 == id { print $2; exit }' "$(state_file)" 2>/dev/null)
        printf '%s\t%s\t%s %-22s %-34s %s\n' "$id" "$([ -n "$date" ] && echo 3 || echo 8)" "$([ -n "$date" ] && echo ★ || echo ☆)" "$name" "$what" "$date"
    # The ones you have go first
    done | sort -s -t $'\t' -k 2,2n
}

REFRESH=5
list_menu
