LIST_ENTER=""
LIST_EMPTY="Fill in the schedule in the settings of this gadget."

items() {
    local days day name text
    while read -r days day name; do
        case "$days" in 0) text=today ;; 1) text=tomorrow ;; *) text="in $days days" ;; esac
        printf '%s\t%s\t%-22s %-12s %s\n' "$name $day" "$([ "$days" -le 1 ] && echo 3 || echo 8)" "$name" "$(day_text "$day")" "$text"
    done < <(list_bins)
}

list_menu
