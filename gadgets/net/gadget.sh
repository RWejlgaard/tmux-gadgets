. "$ROOT/lib/system.sh"

NAME="Traffic"
LABEL="NET:"
CATEGORY="Network"
ABOUT="How much you're downloading and uploading per second."
MENU="History of the downloads, and the total of each network device"
MENU_SIZE=76x24
SETTINGS=(
    "device|Network device (empty for all)|text|"
)

# Prints "<device> <bytes received> <bytes sent>" for each real device, so not for what
# goes through one of those anyway, such as a VPN
list_devices() {
    local wanted
    wanted=$(setting device)
    if [ "$OS" = "Darwin" ]; then
        # The column with the address can be missing, so count from the end. A Mac has several
        # that are never used, for its ports.
        netstat -ibn 2>/dev/null | awk -v wanted="$wanted" '
            $3 ~ /^<Link/ && (wanted == "" ? $1 ~ /^en/ && $(NF - 4) + $(NF - 1) > 0 : $1 == wanted) { print $1, $(NF - 4), $(NF - 1) }'
        return
    fi
    awk -F'[: ]+' -v wanted="$wanted" 'NR > 2 {
        sub(/^ +/, ""); $0 = $0
        if (wanted != "" ? $1 == wanted : (system("test -e /sys/class/net/" $1 "/device") == 0)) print $1, $2, $10
    }' /proc/net/dev 2>/dev/null
}

gadget_status() {
    local received sent down up
    read -r received sent < <(list_devices | awk '{ r += $2; s += $3 } END { if (NR) printf "%.0f %.0f\n", r, s }')
    [ -z "$sent" ] && return
    read -r down up < <(rates "$received" "$sent")
    [ -z "$up" ] && return
    record "$((down / 1024))"
    echo "↓$(human "$down") ↑$(human "$up")"
}
