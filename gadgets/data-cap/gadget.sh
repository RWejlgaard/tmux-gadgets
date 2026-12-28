. "$ROOT/lib/system.sh"

NAME="Data limit"
LABEL="DATA:"
CATEGORY="Network"
ABOUT="Counts what you use while you're on a network with a limit, such as the hotspot of your phone."
MENU="What's left, and how much you can use a day"
MENU_SIZE=70x16
NEEDS="NetworkManager or iwgetid on Linux"
SETTINGS=(
    "networks|Networks with a limit, separated by commas|text|"
    "limit|Limit (GB)|number|50"
    "day|Starts over on day of the month|number|1"
    "warn|Yellow from (%)|number|75"
    "crit|Red from (%)|number|90"
)

# The names of the networks you're on
current_networks() {
    if [ "$OS" = Darwin ]; then
        ipconfig getsummary en0 2>/dev/null | sed -n 's/^ *SSID : //p'
        networksetup -getairportnetwork en0 2>/dev/null | sed -n 's/^Current Wi-Fi Network: //p'
    elif has nmcli; then
        LC_ALL=C nmcli -t -e no -f NAME connection show --active 2>/dev/null
    elif has iwgetid; then
        iwgetid -r 2>/dev/null
    fi
}

on_limited() {
    local networks name
    networks=",$(setting networks | sed 's/ *, */,/g'),"
    [ "$networks" = ",," ] && return 1
    while IFS= read -r name; do
        [ -n "$name" ] && [[ "$networks" = *",$name,"* ]] && return 0
    done < <(cached 15 current_networks)
    return 1
}

# The day that this month of the limit started on, as yyyy-mm-dd
period_start() {
    local year month day start
    read -r year month day <<< "$(date '+%Y %m %d')"
    start=$(setting day) month=$((10#$month)) day=$((10#$day))
    # Every month has this one
    [ "$start" -gt 28 ] && start=28
    [ "$day" -lt "$start" ] && month=$((month - 1))
    [ "$month" -eq 0 ] && month=12 year=$((year - 1))
    printf '%s-%02d-%02d\n' "$year" "$month" "$start"
}

# The state has "<start of the period> <bytes used> <counter>", with a counter of - while
# you're on another network
count_data() {
    local period counter=- period_before="" used=0 before=-
    period=$(period_start)
    { read -r period_before used before < "$(state_file)"; } 2>/dev/null
    [ "$period" = "$period_before" ] || used=0
    if on_limited; then
        # What the traffic gadget counts
        counter=$( (load_gadget net && list_devices) | awk '{ n += $2 + $3 } END { printf "%.0f", n }')
        [ "$before" != - ] && [ "$counter" -ge "$before" ] && used=$((used + counter - before))
    fi
    echo "$period $used $counter" | save_state
}

gadget_status() {
    local used="" limit counter=- percent
    [ -n "$NO_RECORD" ] || [ -z "$(setting networks)" ] || count_data
    { read -r _ used counter < "$(state_file)"; } 2>/dev/null
    # Only on that network
    [ -n "$used" ] && [ "$counter" != - ] || return
    limit=$(setting limit)
    [ "$limit" -gt 0 ] || return
    percent=$((used / 10000000 / limit))
    paint "$(level "$percent")" "$((used / 1000000000)) of $limit GB"
}
