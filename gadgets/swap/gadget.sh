. "$ROOT/lib/system.sh"

NAME="Swap"
LABEL="SWAP:"
CATEGORY="System"
ABOUT="How much memory had to move to swap. Hidden while that is little."
MENU="History, and which programs it's from"
MENU_SIZE=76x27
SETTINGS=(
    "from|Show from (MB)|number|512"
    "warn|Yellow from (MB)|number|512"
    "crit|Red from (MB)|number|4096"
)

# Prints "<used> <total>" in megabytes
read_swap() {
    if [ "$OS" = "Darwin" ]; then
        # vm.swapusage: total = 2048.00M  used = 1003.25M  free = 1044.75M
        sysctl vm.swapusage 2>/dev/null | awk '{ printf "%.0f %.0f\n", $7, $4 }'
    else
        awk '/^SwapTotal/ { t = $2 } /^SwapFree/ { f = $2 } END { if (t) printf "%.0f %.0f\n", (t - f) / 1024, t / 1024 }' /proc/meminfo 2>/dev/null
    fi
}

gadget_status() {
    local used total
    read -r used total < <(read_swap)
    [ -z "$total" ] && return
    record "$used"
    [ "$used" -ge "$(setting from)" ] && paint "$(level "$used")" "$(human $((used * 1048576)))"
}
