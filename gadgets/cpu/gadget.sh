NAME="CPU"
LABEL="CPU:"
CATEGORY="System"
ABOUT="How busy the processor is."
MENU="History, load and top processes"
MENU_SIZE=76x30
SETTINGS=(
    "warn|Yellow from (%)|number|50"
    "crit|Red from (%)|number|80"
)

# Prints the time spent working and the time in total since boot
cpu_times() {
    awk '/^cpu /{ print $2 + $3 + $4 + $6 + $7 + $8, $2 + $3 + $4 + $5 + $6 + $7 + $8 }' /proc/stat
}

gadget_status() {
    local percent busy total busy_before total_before
    if [ "$OS" = "Darwin" ]; then
        percent=$(top -l 1 -n 0 2>/dev/null |
            awk '/CPU usage/{ for (i = 1; i <= NF; i++) if ($i == "idle") printf "%.0f", 100 - $(i - 1) }')
        [ -z "$percent" ] && return
    else
        read -r busy_before total_before <<< "$(cpu_times)"
        sleep 0.5
        read -r busy total <<< "$(cpu_times)"
        [ "$total" -gt "$total_before" ] || return
        percent=$(((busy - busy_before) * 100 / (total - total_before)))
    fi
    record "$percent"
    paint "$(level "$percent")" "$percent%"
}
