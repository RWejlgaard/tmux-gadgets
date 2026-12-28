. "$ROOT/lib/system.sh"

NAME="Power cost"
LABEL="POWER:"
CATEGORY="Hardware"
ABOUT="What the electricity of your processor has cost today. The screen and the rest of the computer aren't in it."
MENU="The power it uses now, and the days before"
MENU_SIZE=60x18
NEEDS="Linux. The counters of the processor are often only for root, but it also knows AMD laptop chips, and laptops while they run on their battery"
SETTINGS=(
    "price|Price of a kWh|text|0.27"
    "currency|Currency|text|£"
)

# Prints "counter <microjoules>" or "power <microwatts>"
read_power() {
    local file dir total=0 found="" value vram
    for file in /sys/class/powercap/intel-rapl:[0-9]/energy_uj /sys/class/powercap/intel-rapl:[0-9][0-9]/energy_uj; do
        { read -r value < "$file"; } 2>/dev/null && total=$((total + value)) found=1
    done
    [ -n "$found" ] && { echo "counter $total"; return; }
    for dir in /sys/class/hwmon/hwmon*; do
        [ "$(cat "$dir/name" 2>/dev/null)" = amdgpu ] || continue
        # A graphics card has memory of its own, and one in the processor hardly any. For
        # that one this is the power of the whole chip.
        vram=$(cat "$dir/device/mem_info_vram_total" 2>/dev/null)
        [ "${vram:-0}" -lt 4000000000 ] || continue
        value=$(cat "$dir/power1_average" "$dir/power1_input" 2>/dev/null | head -n 1)
        [ -n "$value" ] && { echo "power $value"; return; }
    done
    for dir in /sys/class/power_supply/BAT*; do
        [ "$(cat "$dir/status" 2>/dev/null)" = Discharging ] && value=$(cat "$dir/power_now" 2>/dev/null) &&
            { echo "power $value"; return; }
    done
}

# Adds what was used since the last time. The state has
# "<time> <kind> <value> <microwatts now>", and the one called days has "<date> <joules>".
count_power() {
    local kind="" value="" now before=0 kind_before="" value_before=0 watts="" elapsed joules=0
    read -r kind value < <(read_power)
    [ -n "$value" ] || return
    now=$(date +%s)
    { read -r before kind_before value_before watts < "$(state_file)"; } 2>/dev/null
    elapsed=$((now - before))
    [ "$elapsed" -ge 2 ] || return
    # Not for the time that it was asleep or nobody looked
    if [ "$elapsed" -le 300 ] && [ "$kind" = "$kind_before" ]; then
        if [ "$kind" = power ]; then watts=$value
        elif [ "$value" -ge "$value_before" ]; then watts=$(((value - value_before) / elapsed)); fi
        joules=$((${watts:-0} * elapsed / 1000000))
    fi
    echo "$now $kind $value ${watts:-0}" | save_state
    cat "$(state_file days)" 2>/dev/null | awk -v today="$(date +%Y-%m-%d)" -v joules="$joules" '
        $1 == today { $2 += joules; seen = 1 }
        { line[++n] = $0 }
        END { if (!seen) line[++n] = today " " joules; for (i = (n > 60 ? n - 59 : 1); i <= n; i++) print line[i] }
    ' | save_state days
}

# cost <joules>
cost() {
    awk -v joules="$1" -v price="$(setting price)" 'BEGIN { sub(/,/, ".", price); printf "%.2f\n", joules / 3600000 * price }'
}

gadget_status() {
    local date="" joules=""
    [ -n "$NO_RECORD" ] || count_power
    read -r date joules < <(tail -n 1 "$(state_file days)" 2>/dev/null)
    [ "$date" = "$(date +%Y-%m-%d)" ] && plain "$(setting currency)$(cost "$joules") today"
}
