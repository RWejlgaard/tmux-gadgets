. "$ROOT/lib/system.sh"

NAME="GPU"
LABEL="GPU:"
CATEGORY="System"
ABOUT="How busy the graphics card is, and how much of its memory is in use."
MENU="History, memory and temperature"
MENU_SIZE=76x24
NEEDS="An AMD card on Linux, an NVIDIA one with nvidia-smi, or macOS"
SETTINGS=(
    "warn|Yellow from (%)|number|60"
    "crit|Red from (%)|number|90"
    "memory|Show the memory|on,off|on"
)

# Prints "<busy %> <memory used in MB> <memory in MB> <temperature> <name>" for the first
# card, with - for what it doesn't tell
read_gpu() {
    local dir used total temp
    if [ "$OS" = "Darwin" ]; then
        ioreg -r -d 1 -w 0 -c IOAccelerator 2>/dev/null | awk '
            match($0, /"Device Utilization %"=[0-9]+/) { busy = substr($0, RSTART + 23, RLENGTH - 23) }
            match($0, /"In use system memory"=[0-9]+/) { used = int(substr($0, RSTART + 23, RLENGTH - 23) / 1048576) }
            match($0, /"model" = "[^"]*"/) { name = substr($0, RSTART + 11, RLENGTH - 12) }
            END { if (busy != "") print busy, (used == "" ? "-" : used), "-", "-", (name == "" ? "GPU" : name) }'
        return
    fi
    if has nvidia-smi; then
        nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu,name --format=csv,noheader,nounits 2>/dev/null |
            awk -F ', *' '$1 ~ /^[0-9]+$/ { print $1, $2, $3, $4, $5; exit }' | grep . && return
    fi
    for dir in /sys/class/drm/card*/device; do
        [ -r "$dir/gpu_busy_percent" ] || continue
        read -r used < "$dir/mem_info_vram_used"
        read -r total < "$dir/mem_info_vram_total"
        temp=$(cat "$dir"/hwmon/hwmon*/temp1_input 2>/dev/null | head -n 1)
        echo "$(cat "$dir/gpu_busy_percent") $((${used:-0} / 1048576)) $((${total:-0} / 1048576)) $([ -n "$temp" ] && echo $((temp / 1000)) || echo -) AMD"
        return
    done 2>/dev/null
}

record_gpu() {
    local line
    line=$(read_gpu)
    [ -n "$line" ] || return
    record "${line%% *}"
    echo "$line"
}

gadget_status() {
    local busy used total temp name memory=""
    read -r busy used total temp name < <(cached 5 record_gpu)
    [ -z "$busy" ] && return
    [ "$(setting memory)" = on ] && [ "$used" != - ] && memory=" $(human $((used * 1048576)))"
    echo "$(paint "$(level "$busy")" "$busy%")$memory"
}
