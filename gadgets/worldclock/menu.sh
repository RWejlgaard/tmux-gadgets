# Minutes that the time shown is away from now
shift_minutes=0
# Where the hours start, and the time that belongs to the first one
HOURS_X=30
first_hour=0

# at <time> <format>, with the time in seconds since 1970
if date -r 0 +%s >/dev/null 2>&1 && ! date -d @0 +%s >/dev/null 2>&1; then
    at() { date -r "$1" "+$2"; }
else
    at() { date -d "@$1" "+$2"; }
fi

# offset <+hhmm>: in seconds
offset() {
    local seconds=$((10#${1:1:2} * 3600 + 10#${1:3:2} * 60))
    [ "${1:0:1}" = - ] && seconds=-$seconds
    echo "$seconds"
}

# row <zone or empty> <name> <time>
row() {
    local zone_offset text day hour i start colour
    if [ -n "$1" ]; then
        text=$(TZ=$1 at "$3" '%z %H:%M %a')
    else
        text=$(at "$3" '%z %H:%M %a')
    fi
    read -r zone_offset text day <<< "$text"
    zone_offset=$(offset "$zone_offset")
    printf '  %-15s %s%s%s %-4s ' "${2:0:15}" "$BOLD" "$text" "$RESET" "$day"
    for ((i = 0; i < 24; i++)); do
        start=$((first_hour + i * 3600))
        hour=$(((start + zone_offset) / 3600 % 24))
        # Working hours, the rest of the day, and the night
        if [ "$hour" -ge 9 ] && [ "$hour" -lt 17 ]; then colour=2
        elif [ "$hour" -ge 7 ] && [ "$hour" -lt 23 ]; then colour=3
        else colour=8; fi
        printf -v text '%02d' "$hour"
        if [ "$3" -ge "$start" ] && [ "$3" -lt $((start + 3600)) ]; then
            printf '%s%s%s' "$BOLD" "$text" "$RESET"
        else
            # All of them would be hard to read
            [ $((hour % 2)) -eq 1 ] && text="  "
            printf '%s[48;5;%d;38;5;0m%s%s' "$ESC" "$colour" "$text" "$RESET"
        fi
    done
    printf '\n\n'
}

draw() {
    local now zone when="Now" sign=+ minutes=$shift_minutes local_offset
    now=$(($(date +%s) + shift_minutes * 60))
    # Midnight here
    local_offset=$(offset "$(at "$now" %z)")
    first_hour=$(((now + local_offset) / 86400 * 86400 - local_offset))
    if [ "$minutes" -ne 0 ]; then
        [ "$minutes" -lt 0 ] && sign=- minutes=$((-minutes))
        when=$(printf 'Now %s %d:%02d' "$sign" $((minutes / 60)) $((minutes % 60)))
    fi
    printf '\n  %s%s%s   %s%s%s\n\n' "$BOLD" "$NAME" "$RESET" "$DIM" "$when" "$RESET"
    row "" Here "$now"
    while read -r zone; do
        row "$zone" "$(city "$zone")" "$now"
    done < <(zone_list)
}

on_key() {
    case "$1" in
        Left|h) shift_minutes=$((shift_minutes - 60)) ;;
        Right|l) shift_minutes=$((shift_minutes + 60)) ;;
        Up|k) shift_minutes=$((shift_minutes + 15)) ;;
        Down|j) shift_minutes=$((shift_minutes - 15)) ;;
        t) shift_minutes=0 ;;
    esac
}

on_click() {
    local now column
    [ "$1" -ge "$HOURS_X" ] && [ "$1" -lt $((HOURS_X + 48)) ] || return
    now=$(date +%s)
    # The start of the hour that was clicked
    column=$((($1 - HOURS_X) / 2))
    shift_minutes=$(((first_hour + column * 3600 - now) / 60))
}

REFRESH=1
FOOTER="←→ hour   ↑↓ 15 minutes   t now   q close"
ui_loop
