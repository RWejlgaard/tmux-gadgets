LIST_ENTER=""
LIST_EMPTY="Fill in dates in the settings, like holiday=2027-02-07."

items() {
    local days day name
    while read -r days day name; do
        printf '%s %s\t2\t%-22s %-12s %s days\n' "$name" "$day" "$name" "$(day_text "$day")" "$days"
    done < <(list_dates)
}

list_menu
