NAME="Temperature"
LABEL="TEMP:"
CATEGORY="System"
ABOUT="Temperature of the processor."
MENU="History and all sensors"
MENU_SIZE=76x28
NEEDS="lm-sensors for the list of sensors, osx-cpu-temp on macOS"
SETTINGS=(
    "warn|Yellow from (°C)|number|60"
    "crit|Red from (°C)|number|80"
)

gadget_status() {
    local dir temp=""
    if [ "$OS" = "Darwin" ]; then
        # macOS has no command for this itself
        command -v osx-cpu-temp >/dev/null 2>&1 || return
        temp=$(osx-cpu-temp 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -n 1)
        temp=${temp%.*}
    else
        # The processor's own sensor: AMD, Intel, or a small ARM board
        for dir in /sys/class/hwmon/hwmon*; do
            case "$(cat "$dir/name" 2>/dev/null)" in
                k10temp|zenpower|coretemp|cpu_thermal)
                    temp=$(cat "$dir/temp1_input" 2>/dev/null)
                    break
                    ;;
            esac
        done
        [ -n "$temp" ] && temp=$((temp / 1000))
    fi
    [ -z "$temp" ] && return
    record "$temp"
    paint "$(level "$temp")" "${temp}°C"
}
