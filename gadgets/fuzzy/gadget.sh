NAME="Fuzzy clock"
CATEGORY="Time"
ABOUT="The time, as precisely as a friend would tell you."
MENU="The exact time after all, and a calendar"
MENU_SIZE=42x17
SETTINGS=(
    "precision|To the nearest|5 minutes,quarter,hour,part of the day|5 minutes"
    "ish|Say -ish when it's not exact|on,off|on"
)

HOURS=(midnight one two three four five six seven eight nine ten eleven noon)
MINUTES=("" five ten quarter twenty twenty-five half)

# fuzzy_time <hour> <minute>
fuzzy_time() {
    local hour=$1 minute=$2 step=5 total text
    case "$(setting precision)" in
        quarter) step=15 ;;
        hour) step=60 ;;
        "part of the day")
            if [ "$hour" -lt 5 ]; then echo "night"
            elif [ "$hour" -lt 8 ]; then echo "early morning"
            elif [ "$hour" -lt 12 ]; then echo "morning"
            elif [ "$hour" -lt 17 ]; then echo "afternoon"
            elif [ "$hour" -lt 22 ]; then echo "evening"
            else echo "night"; fi
            return
            ;;
    esac
    total=$(((hour * 60 + minute + step / 2) / step * step))
    hour=$((total / 60)) text=""
    if [ $((total % 60)) -gt 30 ]; then
        hour=$((hour + 1))
        text="${MINUTES[$(((60 - total % 60) / 5))]} to "
    elif [ $((total % 60)) -gt 0 ]; then
        text="${MINUTES[$((total % 60 / 5))]} past "
    fi
    hour=$((hour % 24))
    [ "$hour" -gt 12 ] && hour=$((hour - 12))
    text+=${HOURS[$hour]}
    [ "$total" -ne $(($1 * 60 + minute)) ] && [ "$(setting ish)" = on ] && text+="-ish"
    echo "$text"
}

gadget_status() {
    local hour minute
    read -r hour minute < <(date '+%H %M')
    # Without 10#, 08 and 09 would be invalid octal numbers
    fuzzy_time "$((10#$hour))" "$((10#$minute))"
}
