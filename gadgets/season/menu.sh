page() {
    local now i season year start
    now=$(season_now) year=$(date +%Y)
    for ((i = now - 2; i <= now + 6; i++)); do
        season=${SEASONS[$(((i + ${#SEASONS[@]}) % ${#SEASONS[@]}))]}
        start=$(day_text "$(day_number "$year-${season%%|*}")")
        start=${start#* }
        if [ "$i" -eq "$now" ]; then printf '%s %-8s %-40s%s\n' "$REV" "$start" "${season#*|}" "$RESET"
        elif [ "$i" -lt "$now" ]; then printf '%s %-8s %s%s\n' "$DIM" "$start" "${season#*|}" "$RESET"
        else printf ' %-8s %s\n' "$start" "${season#*|}"; fi
    done
}

show_page
