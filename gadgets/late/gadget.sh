. "$ROOT/lib/system.sh"

NAME="Bedtime"
CATEGORY="Time"
ABOUT="Hidden until your bedtime, and then it gets redder."
MENU="How much sleep you can still get"
MENU_SIZE=50x12
SETTINGS=(
    "bedtime|Bedtime|text|23:00"
    "wake|You get up at|text|07:00"
)

# Prints the minutes since your bedtime and until you get up, or nothing during the day
bedtime() {
    local now bed wake late left
    now=$(clock_minutes "$(date +%H:%M)")
    bed=$(clock_minutes "$(setting bedtime)") && wake=$(clock_minutes "$(setting wake)") || return
    # Either of them can be after midnight
    late=$(((now - bed + 1440) % 1440)) left=$(((wake - now + 1440) % 1440))
    [ $((late + left)) -eq $(((wake - bed + 1440) % 1440)) ] && [ "$left" -gt 0 ] && echo "$late $left"
}

gadget_status() {
    local late=""
    read -r late _ < <(bedtime)
    [ -z "$late" ] && return
    if [ "$late" -lt 30 ]; then paint yellow "GO TO BED"
    elif [ "$late" -lt 60 ]; then paint colour208 "GO TO BED"
    elif [ "$late" -lt 120 ]; then paint colour202 "GO TO BED"
    else paint red "GO TO BED!"; fi
}
