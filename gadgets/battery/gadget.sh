NAME="Battery"
LABEL="BAT:"
CATEGORY="Hardware"
ABOUT="Charge, and the time until it's empty or full."
MENU="History, power draw, health and power profile"
MENU_SIZE=76x22
NEEDS="powerprofilesctl for the power profile"
SETTINGS=(
    "warn|Yellow from (%)|number|50"
    "crit|Red from (%)|number|20"
    "time|Time left|on,off|on"
)

# These set percent, and remain to the minutes left if that's known
battery_macos() {
    # ioreg reports a usable TimeRemaining (minutes) even when pmset
    # still says "(no estimate)" shortly after un/plugging.
    local data cur max
    data=$(ioreg -rn AppleSmartBattery 2>/dev/null)
    cur=$(echo "$data" | awk -F' = ' '/"AppleRawCurrentCapacity"/{print $2; exit}')
    max=$(echo "$data" | awk -F' = ' '/"AppleRawMaxCapacity"/{print $2; exit}')
    remain=$(echo "$data" | awk -F' = ' '/"TimeRemaining"/{print $2; exit}')
    if [ -z "$cur" ] || [ -z "$max" ]; then
        # macOS 27 doesn't have the raw ones any more
        cur=$(echo "$data" | awk -F' = ' '/^[ |]*"CurrentCapacity" = /{print $2; exit}')
        max=$(echo "$data" | awk -F' = ' '/^[ |]*"MaxCapacity" = /{print $2; exit}')
    fi
    [ "${max:-0}" -gt 0 ] || return
    percent=$((cur * 100 / max))
    # 65535 is the sentinel for "not yet calculated".
    [ "${remain:-0}" -lt 65535 ] || remain=""
}

battery_linux() {
    local bat dir status rate_attr charge_attr charge_now rate_now charge_full
    bat=$(ls /sys/class/power_supply/ 2>/dev/null | grep -m1 '^BAT')
    [ -z "$bat" ] && return
    dir="/sys/class/power_supply/$bat"
    [ -r "$dir/capacity" ] || return
    percent=$(<"$dir/capacity")
    status=$(<"$dir/status")
    if [ -r "$dir/charge_now" ] && [ -r "$dir/current_now" ]; then
        charge_attr=charge_now; rate_attr=current_now
    elif [ -r "$dir/energy_now" ] && [ -r "$dir/power_now" ]; then
        charge_attr=energy_now; rate_attr=power_now
    fi
    if [ -n "$rate_attr" ]; then
        charge_now=$(<"$dir/$charge_attr")
        rate_now=$(<"$dir/$rate_attr")
        if [ "$rate_now" -gt 0 ] 2>/dev/null; then
            if [ "$status" = "Discharging" ]; then
                remain=$(( charge_now * 60 / rate_now ))
            elif [ "$status" = "Charging" ] && [ -r "$dir/${charge_attr%_now}_full" ]; then
                charge_full=$(<"$dir/${charge_attr%_now}_full")
                remain=$(( (charge_full - charge_now) * 60 / rate_now ))
            fi
        fi
    fi
}

gadget_status() {
    local percent="" remain="" left=""
    if [ "$OS" = "Darwin" ]; then battery_macos; else battery_linux; fi
    [ -z "$percent" ] && return
    record "$percent"
    if [ "${remain:-0}" -gt 0 ] && [ "$(setting time)" = on ]; then
        left="$((remain % 60))m"
        [ "$remain" -ge 60 ] && left="$((remain / 60))h $left"
        left=" - $left"
    fi
    echo "$(paint "$(level "$percent")" "$percent%")$left"
}
