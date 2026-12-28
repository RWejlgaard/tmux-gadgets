. "$ROOT/lib/system.sh"

NAME="UPS"
LABEL="UPS:"
CATEGORY="Hardware"
ABOUT="Tells when the power is out and your UPS has taken over. Hidden while there is power."
MENU="What the UPS says"
MENU_SIZE=60x22
NEEDS="NUT or apcupsd, nothing on macOS"
SETTINGS=(
    "show|Also show while there is power|on,off|off"
    "warn|Yellow from (minutes left)|number|30"
    "crit|Red from (minutes left)|number|10"
)

# Prints "<power|battery> <percentage or -> <minutes or ->"
read_ups() {
    if has upsc; then
        ups_details | awk -F ': ' '
            $1 == "ups.status" { on = $2 ~ /OB/ ? "battery" : "power" }
            $1 == "battery.charge" { charge = $2 + 0 }
            $1 == "battery.runtime" { left = int($2 / 60) }
            END { if (on != "") print on, (charge == "" ? "-" : charge), (left == "" ? "-" : left) }'
    elif has apcaccess; then
        ups_details | awk -F ' *: *' '
            $1 == "STATUS" { on = $2 ~ /ONBATT/ ? "battery" : "power" }
            $1 == "BCHARGE" { charge = int($2) }
            $1 == "TIMELEFT" { left = int($2) }
            END { if (on != "") print on, (charge == "" ? "-" : charge), (left == "" ? "-" : left) }'
    elif [ "$OS" = "Darwin" ]; then
        # The battery of a laptop is called InternalBattery
        pmset -g batt 2>/dev/null | awk '
            /drawing from/ { on = /UPS Power/ ? "battery" : "power" }
            /^ *-/ && !/InternalBattery/ && match($0, /[0-9]+%/) {
                charge = substr($0, RSTART, RLENGTH - 1); left = "-"
                if (match($0, /[0-9]+:[0-9][0-9]/)) { split(substr($0, RSTART, RLENGTH), time, ":"); left = time[1] * 60 + time[2] }
            }
            END { if (charge != "") print on, charge, left }'
    fi
}

ups_details() {
    if has upsc; then
        upsc "$(upsc -l 2>/dev/null | head -n 1)" 2>/dev/null
    elif has apcaccess; then
        apcaccess 2>/dev/null
    elif [ "$OS" = "Darwin" ]; then
        pmset -g batt
    fi
}

gadget_status() {
    local on charge left
    read -r on charge left < <(cached 10 read_ups)
    if [ "$on" = battery ]; then
        if [ "$left" = - ]; then paint red "on battery, $charge%"
        else paint "$(level "$left" | sed 's/green/yellow/')" "on battery, ${left}m"; fi
    elif [ "$on" = power ] && [ "$(setting show)" = on ]; then
        paint green "$charge%"
    fi
}
