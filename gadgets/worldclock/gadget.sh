NAME="World clock"
CATEGORY="Time"
ABOUT="The time in other time zones. Use names like Asia/Tokyo."
MENU="Compare the hours of the day between time zones"
MENU_SIZE=80x18
SETTINGS=(
    "zones|Time zones, separated by spaces|text|America/New_York Asia/Tokyo"
    "max|How many on the status bar|number|1"
    "format|Format|text|%H:%M"
)

# Prints the time zones that exist. For others, date shows UTC without a warning.
zone_list() {
    local -a words=()
    local word
    read -ra words <<< "$(setting zones)"
    for word in ${words[@]+"${words[@]}"}; do
        [[ "$word" =~ ^[A-Za-z0-9_+-]+(/[A-Za-z0-9_+-]+)*$ ]] || continue
        [ -f "/usr/share/zoneinfo/$word" ] || [ -f "/etc/zoneinfo/$word" ] || continue
        echo "$word"
    done
}

# city <zone>: the last part of its name
city() {
    local name=${1##*/}
    printf '%s\n' "${name//_/ }"
}

gadget_status() {
    local zone out="" count=0 max
    max=$(setting max)
    while read -r zone; do
        count=$((count + 1))
        [ "$count" -gt "$max" ] && break
        out+="${out:+  }$(city "$zone") $(TZ=$zone date "+$(setting format)")"
    done < <(zone_list)
    [ -n "$out" ] && plain "$out"
}
