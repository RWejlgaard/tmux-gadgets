page() {
    local now midnight hour
    now=$(date +%s)
    midnight=$(epoch "$(date +%Y-%m-%d)")
    printf '%s%s%s   %s\n\n' "$BOLD" "$(to_beats "$now")" "$RESET" "$(date +%H:%M:%S)"
    for ((hour = 0; hour < 24; hour += 3)); do
        printf '%02d:00  %s      %02d:30  %s\n' "$hour" "$(to_beats $((midnight + hour * 3600)))" $((hour + 1)) "$(to_beats $((midnight + hour * 3600 + 5400)))"
    done
}

REFRESH=1
show_page
