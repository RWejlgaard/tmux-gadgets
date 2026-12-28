page() {
    local up
    up=$(uptime_seconds)
    awk -v days=$((up / 86400)) 'BEGIN {
        # A ring is a month, and the bark goes around it
        size = days / 30 + 1.5; if (size > 6) size = 6
        for (y = -6; y <= 6; y++) {
            line = ""
            for (x = -14; x <= 14; x++) {
                d = sqrt(x * x / 4 + y * y)
                line = line (d > size + 0.5 ? " " : (d > size - 0.5 ? "#" : (int(d + 0.5) % 2 ? "·" : "o")))
            }
            if (line ~ /[^ ]/) print "    " line
        }
    }'
    printf '\nOn for %s. %s\n' "$(long_duration "$up")" "$([ "$up" -gt 7776000 ] && echo "It could use an update." || echo "Still a young tree.")"
}

show_page
