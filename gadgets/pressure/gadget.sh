NAME="Pressure"
LABEL="PRESSURE:"
CATEGORY="System"
ABOUT="How much of the time programs wait for the processor, memory or disk. Hidden while there is little of that."
MENU="History, and each kind over time"
MENU_SIZE=76x23
NEEDS="Linux with pressure stall information"
SETTINGS=(
    "from|Show from (%)|number|5"
    "warn|Yellow from (%)|number|15"
    "crit|Red from (%)|number|40"
)

# Prints "<percentage> <cpu|mem|disk>" for the worst of the last 10 seconds
worst_pressure() {
    local kind
    for kind in cpu memory io; do
        # some avg10=0.00 avg60=0.00 avg300=0.00 total=0
        awk -v kind="$kind" '$1 == "some" {
            sub(/avg10=/, "", $2); sub(/memory/, "mem", kind); sub(/io/, "disk", kind)
            printf "%.0f %s\n", $2, kind
        }' "/proc/pressure/$kind"
    done 2>/dev/null | sort -rn | head -n 1
}

gadget_status() {
    local percent kind
    read -r percent kind < <(worst_pressure)
    [ -z "$kind" ] && return
    record "$percent"
    [ "$percent" -ge "$(setting from)" ] && paint "$(level "$percent")" "$kind $percent%"
}
