page() {
    local start end top from light any=""
    [ -n "$(setting place)" ] || { echo "Fill in your place in the settings of this gadget."; return; }
    # shellcheck disable=SC2016 # it's for awk
    with_orbit 'BEGIN {
        read_orbit(one, two); satellite(now, lat, lon)
        printf "Now above %.1f°%s %.1f°%s\n\n", (sat_lat < 0 ? -sat_lat : sat_lat), (sat_lat < 0 ? "S" : "N"), (sat_lon < 0 ? -sat_lon : sat_lon), (sat_lon < 0 ? "W" : "E")
    }' || echo "Checking..."
    while read -r start end top from light; do
        [ -z "$any" ] && printf '%s%-12s %-8s %-8s %-6s%s\n' "$DIM" "In" "Lasts" "Highest" "From" "$RESET"
        any=1
        printf '%-12s %-8s %-9s %-6s %s\n' "$([ "$start" -gt "$(date +%s)" ] && long_duration $((start - $(date +%s))) || echo now)" "$(duration $((end - start)))" "${top}°" "$from" "$([ "$light" = light ] && echo "in daylight")"
    done < <(passes | head -n $((ROWS - 7)))
}

show_page
