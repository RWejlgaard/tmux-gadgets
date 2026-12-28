. "$ROOT/lib/fun.sh"

NAME="Weather inside"
LABEL="INSIDE:"
CATEGORY="Fun"
ABOUT="The weather in your computer."
MENU="The forecast"
MENU_SIZE=58x15

# Prints "<sky> <tab> <text>": wind is the processor, rain is the disk, and it's humid if
# the memory is full
weather() {
    local cpu mem temp
    cpu=$(value_of cpu) mem=$(value_of mem) temp=$(value_of temp)
    cpu=${cpu:-0} mem=${mem:-0}
    if [ "$cpu" -ge 90 ]; then printf 'storm\tHurricane, %s%% CPU\n' "$cpu"
    elif [ "$cpu" -ge 60 ]; then printf 'wind\tStormy, %s%% CPU\n' "$cpu"
    elif [ "${temp:-0}" -ge 80 ]; then printf 'sun\tHeatwave, %s°C\n' "$temp"
    elif [ "$mem" -ge 85 ]; then printf 'rain\tDownpour, %s%% RAM\n' "$mem"
    elif [ "$mem" -ge 60 ]; then printf 'cloud\tHumid, %s%% RAM\n' "$mem"
    elif [ "$cpu" -ge 25 ]; then printf 'cloud\tBreezy, %s%% CPU\n' "$cpu"
    elif [ "${temp:-0}" -ge 60 ]; then printf 'sun\tWarm, %s°C\n' "$temp"
    else printf 'sun\tSunny%s\n' "${temp:+, ${temp}°C}"; fi
}

gadget_status() {
    local text
    IFS=$'\t' read -r _ text < <(weather)
    plain "$text"
}
