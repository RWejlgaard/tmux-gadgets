. "$ROOT/lib/system.sh"

NAME="Rain"
LABEL="RAIN:"
CATEGORY="Other"
ABOUT="Tells when it's about to rain. Asks open-meteo.com about the place you fill in."
MENU="The next hours"
MENU_SIZE=60x18
NEEDS="curl"
SETTINGS=(
    "place|Latitude and longitude, like 55.7,12.6|text|"
    "within|Show within (minutes)|number|60"
)

# Prints "<time> <millimetres an hour>" for each quarter of an hour
fetch_rain() {
    [[ "$(setting place)" =~ ^(-?[0-9]+\.?[0-9]*),(-?[0-9]+\.?[0-9]*)$ ]] || return 1
    curl --silent --fail --max-time 15 "https://api.open-meteo.com/v1/forecast?latitude=${BASH_REMATCH[1]}&longitude=${BASH_REMATCH[2]}&minutely_15=precipitation&forecast_minutely_15=12&timezone=UTC&timeformat=unixtime" |
        awk '
            function list(name, into, s) {
                # The first one with that name is the unit
                s = $0; sub(/.*"minutely_15":/, "", s)
                if (!match(s, "\"" name "\":\\[[^]]*")) return 0
                s = substr(s, RSTART, RLENGTH); sub(/.*\[/, "", s)
                return split(s, into, ",")
            }
            { n = list("time", t); if (n == 0 || list("precipitation", mm) != n) exit 1; for (i = 1; i <= n; i++) print t[i], mm[i] * 4 }'
}

rain() {
    [ -n "$(setting place)" ] && has curl && cached 600 fetch_rain "$(setting place)"
}

gadget_status() {
    local now first
    now=$(date +%s)
    # Less than this is only a drop here and there
    first=$(rain | awk -v now="$now" '$1 + 900 > now && $2 >= 0.2 { print $1; exit }')
    [ -n "$first" ] || return
    first=$(((first - now) / 60))
    if [ "$first" -le 0 ]; then paint blue "now"
    elif [ "$first" -le "$(setting within)" ]; then paint blue "in ${first}m"; fi
}
