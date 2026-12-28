page() {
    local part lit days
    read -r part lit < <(phase)
    awk -v part="$part" 'BEGIN {
        turn = cos(part * 0.006283185307)
        for (y = -4; y <= 4; y++) {
            half = 4.4 * 4.4 - y * y; half = half > 0 ? sqrt(half) : 0; line = "    "
            for (x = -9; x <= 9; x++) {
                at = x / 2
                if (at < -half || at > half) { line = line " "; continue }
                # The edge of the shadow is an ellipse
                lit = part < 500 ? at > turn * half : at < -turn * half
                line = line (lit ? "█" : "░")
            }
            print line
        }
    }'
    days=$(((1000 - part) * 2953 / 100000)) part=$((part < 500 ? 500 - part : 1500 - part))
    printf '\n%s%% is lit. New in %s days, full in %s.\n' "$lit" "$days" $((part * 2953 / 100000))
    [[ "$(setting place)" =~ ^(-?[0-9]+\.?[0-9]*),(-?[0-9]+\.?[0-9]*)$ ]] || return
    # shellcheck disable=SC2016 # it's for awk
    awk -v lat="${BASH_REMATCH[1]}" -v lon="${BASH_REMATCH[2]}" -v midnight="$(epoch "$(date +%Y-%m-%d)")" \
        "$(cat "$ROOT/lib/sky.awk")"$'\n''function clock(m) { return m == "" ? "not today" : sprintf("%02d:%02d", int(m / 60), m % 60) }
        BEGIN {
            was = sun_height(midnight, lat, lon) > -0.833
            for (m = 1; m < 1440; m++) {
                up = sun_height(midnight + m * 60, lat, lon) > -0.833
                if (up && !was) rise = m
                if (!up && was) set = m
                was = up
            }
            printf "The sun rises at %s and sets at %s.\n", clock(rise), clock(set)
        }'
}

show_page
