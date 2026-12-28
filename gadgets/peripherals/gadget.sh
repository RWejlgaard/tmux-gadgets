. "$ROOT/lib/system.sh"

NAME="Device batteries"
CATEGORY="Hardware"
ABOUT="Warns before the battery of your mouse, keyboard or headphones runs out."
MENU="The charge of each device"
MENU_SIZE=60x16
NEEDS="UPower on Linux helps to find them all"
SETTINGS=(
    "warn|Show from (%)|number|20"
    "crit|Red from (%)|number|10"
)

# Prints "<percentage> <tab> <kind> <tab> <name>" for each device, the emptiest first
list_devices() {
    local dir
    if [ "$OS" = "Darwin" ]; then
        ioreg -r -l -k BatteryPercent 2>/dev/null | awk '
            /"Product" = / { name = $0; sub(/.*= "/, "", name); sub(/"$/, "", name) }
            /"BatteryPercent" = / { print $NF "\t" "device" "\t" (name == "" ? "Device" : name); name = "" }'
    elif has upower; then
        LC_ALL=C upower --dump 2>/dev/null | awk '
            function finish() { if (percent != "" && kind != "") print percent "\t" kind "\t" (name == "" ? kind : name) }
            /^Device:/ { finish(); name = percent = kind = "" }
            /^ +model:/ { name = $0; sub(/^ +model: +/, "", name) }
            /^ +percentage:/ { percent = $2 + 0 }
            # The kind is alone on its line. The battery of a laptop has its own gadget.
            /^  [a-z-]+$/ && $1 !~ /^(battery|line-power|ups|unknown)$/ { kind = $1 }
            END { finish() }'
    else
        for dir in /sys/class/power_supply/*; do
            [ "$(cat "$dir/scope" 2>/dev/null)" = Device ] && [ -r "$dir/capacity" ] || continue
            printf '%s\tdevice\t%s\n' "$(cat "$dir/capacity")" "$(cat "$dir/model_name" 2>/dev/null)"
        done
    fi | sort -n
}

gadget_status() {
    local percent kind name
    IFS=$'\t' read -r percent kind name < <(cached 60 list_devices)
    [ -n "$percent" ] && [ "$percent" -le "$(setting warn)" ] || return
    [ "$kind" = device ] && kind=$name
    kind=$(plain "$(printf '%s' "$kind" | tr '[:lower:]' '[:upper:]')")
    echo "$kind: $(paint "$(level "$percent")" "$percent%")"
}
