page() {
    local year day days month first next today
    read -r year day days < <(year_days)
    today=$(day_number "$(date +%Y-%m-%d)")
    printf '%s days left in %s\n\n' "$((days - day))" "$year"
    for month in 1 2 3 4 5 6 7 8 9 10 11 12; do
        first=$(day_number "$year-$month-01")
        [ "$month" -eq 12 ] && next=$(day_number "$((year + 1))-01-01") || next=$(day_number "$year-$((month + 1))-01")
        if [ "$today" -ge "$next" ]; then day=$((next - first)); elif [ "$today" -lt "$first" ]; then day=0; else day=$((today - first)); fi
        printf '%s  %s\n' "$(pick $((month - 1)) Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)" "$(bar "$day" $((next - first)) 30)"
    done
}

show_page
