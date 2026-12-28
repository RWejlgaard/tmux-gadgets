. "$ROOT/lib/fun.sh"

NAME="Space station"
LABEL="ISS:"
CATEGORY="Fun"
ABOUT="Tells when the International Space Station is about to fly over you. Gets its orbit from celestrak.org, and your place stays on this computer."
MENU="The next times, and where it is now"
MENU_SIZE=66x18
NEEDS="curl"
SETTINGS=(
    "place|Latitude and longitude, like 55.7,12.6|text|"
    "before|Show from (minutes before)|number|10"
    "height|At least this high (degrees)|number|15"
    "dark|Only when it's dark|on,off|off"
)

fetch_orbit() {
    curl --silent --fail --max-time 20 'https://celestrak.org/NORAD/elements/gp.php?CATNR=25544&FORMAT=TLE' | tr -d '\r' | grep -E '^[12] 25544'
}

# with_orbit <awk program> [argument of awk...]: runs it with the orbit loaded
with_orbit() {
    local program=$1 orbit lat lon
    shift
    [[ "$(setting place)" =~ ^(-?[0-9]+\.?[0-9]*),(-?[0-9]+\.?[0-9]*)$ ]] || return
    lat=${BASH_REMATCH[1]} lon=${BASH_REMATCH[2]}
    has curl || return
    orbit=$(cached 43200 fetch_orbit)
    [ -n "$orbit" ] || return 1
    awk -v lat="$lat" -v lon="$lon" -v now="$(date +%s)" -v one="${orbit%%$'\n'*}" -v two="${orbit##*$'\n'}" "$@" \
        "$(cat "$ROOT/lib/sky.awk")"$'\n'"$program"
}

# Prints "<start> <end> <highest> <direction it comes from> <dark or light>" for each time
# in the next day
find_passes() {
    # shellcheck disable=SC2016 # it's for awk
    with_orbit 'BEGIN {
        read_orbit(one, two); split("N NE E SE S SW W NW", wind, " ")
        for (t = now - 600; t < now + 86400; t += 20) {
            satellite(t, lat, lon)
            if (sat_height > 10) {
                if (!start) { start = t; from = wind[int(mod(sat_azimuth + 22.5, 360) / 45) + 1]; top = 0 }
                if (sat_height > top) top = sat_height
            } else if (start) {
                if (top >= least) printf "%d %d %.0f %s %s\n", start, t, top, from, (sun_height(start, lat, lon) < -6 ? "dark" : "light")
                start = 0
            }
        }
    }' -v least="$(setting height)"
}

passes() {
    cached 3600 find_passes "$(setting place)" "$(setting height)" | awk -v now="$(date +%s)" '$2 > now'
}

gadget_status() {
    local start="" from="" light="" minutes
    read -r start _ _ from light < <(passes | awk -v dark="$(setting dark)" 'dark == "off" || $5 == "dark"')
    [ -n "$start" ] || return
    minutes=$(((start - $(date +%s)) / 60))
    if [ "$start" -le "$(date +%s)" ]; then paint green "overhead now, from $from"
    elif [ "$minutes" -le "$(setting before)" ]; then paint yellow "overhead in ${minutes}m, $from"; fi
}
