NAME="Fans"
LABEL="FAN:"
CATEGORY="Hardware"
ABOUT="Speed of the fastest fan, in turns per minute."
MENU="History and all fans"
MENU_SIZE=76x23
NEEDS="Linux with a sensor for the fans"
SETTINGS=(
    "warn|Yellow from|number|3500"
    "crit|Red from|number|5000"
    "stopped|Show when they stand still|on,off|off"
)

# Prints "<speed> <name>" for each fan
list_fans() {
    local file name label
    for file in /sys/class/hwmon/hwmon*/fan*_input; do
        [ -r "$file" ] || continue
        name=$(cat "${file%/*}/name" 2>/dev/null)
        label=$(cat "${file%_input}_label" 2>/dev/null)
        [ -n "$label" ] || { label=${file##*/}; label=${label%_input}; }
        echo "$(cat "$file" 2>/dev/null) $name $label"
    done | grep '^[0-9]'
}

gadget_status() {
    local speed
    speed=$(list_fans | sort -rn | head -n 1)
    speed=${speed%% *}
    [ -z "$speed" ] && return
    record "$speed"
    [ "$speed" -gt 0 ] || [ "$(setting stopped)" = on ] || return
    paint "$(level "$speed")" "$speed"
}
