. "$ROOT/lib/system.sh"

NAME="Disk health"
LABEL="DISK:"
CATEGORY="Hardware"
ABOUT="Hidden until a drive says that it's failing, or an array has lost a disk."
MENU="What each drive and array says about itself"
MENU_SIZE=76x18
NEEDS="udisks2 on Linux, or smartctl as root"

# Prints "<ok|bad> <tab> <drive> <tab> <what it says>" for each one
list_health() {
    local disk name drive label warning failing temperature
    if [ "$OS" = "Darwin" ]; then
        for disk in $(diskutil list physical 2>/dev/null | awk '/^\/dev\/disk/ { print $1 }'); do
            diskutil info "$disk" 2>/dev/null | awk -F': +' '
                /Device \/ Media Name/ { name = $2 }
                /SMART Status/ { status = $2 }
                END { if (status != "" && status != "Not Supported") print (status == "Verified" ? "ok" : "bad") "\t" name "\t" status }'
        done
        return
    fi
    # udisks2 asks the drives as root, and tells everyone
    if has busctl && busctl --system status org.freedesktop.UDisks2 >/dev/null 2>&1; then
        for drive in $(busctl --system --list tree org.freedesktop.UDisks2 2>/dev/null | grep '/drives/.'); do
            label=$(health_property "$drive" Drive Model)
            label=${label#\"} label=${label%\"}
            temperature=$(health_property "$drive" NVMe.Controller SmartTemperature)
            [ -z "$temperature" ] && temperature=$(health_property "$drive" Drive.Ata SmartTemperature)
            temperature=${temperature%%.*}
            # In kelvin, and 0 if it doesn't know
            [ "${temperature:-0}" -gt 0 ] && temperature=", $((temperature - 273))°C" || temperature=""
            # A list that starts with how many there are
            warning=$(health_property "$drive" NVMe.Controller SmartCriticalWarning)
            failing=$(health_property "$drive" Drive.Ata SmartFailing)
            if [ "${warning:-0}" != 0 ]; then
                printf 'bad\t%s\twarns about %s\n' "$label" "$(printf '%s' "${warning#* }" | tr -d '"')"
            elif [ "$failing" = true ]; then
                printf 'bad\t%s\tis failing\n' "$label"
            elif [ -n "$warning$failing" ]; then
                printf 'ok\t%s\tis healthy%s\n' "$label" "$temperature"
            fi
        done
    elif [ "$(id -u)" = 0 ] && has smartctl; then
        smartctl --scan | awk '{ print $1 }' | while read -r disk; do
            smartctl -H "$disk" | awk -v disk="$disk" '
                /result: |Health Status: / { status = $NF }
                END { if (status != "") print (status == "PASSED" || status == "OK" ? "ok" : "bad") "\t" disk "\t" status }'
        done
    fi
    # Software RAID, where _ is a missing disk: [UU_]
    awk '
        /^md/ { name = $1 }
        name != "" && match($0, /\[[U_]+\]/) {
            disks = substr($0, RSTART, RLENGTH)
            print (disks ~ /_/ ? "bad" : "ok") "\t" name "\t" (disks ~ /_/ ? "has lost a disk " : "is complete ") disks
            name = ""
        }' /proc/mdstat 2>/dev/null
    has zpool && zpool list -H -o name,health 2>/dev/null | awk -F'\t' '
        { print ($2 == "ONLINE" ? "ok" : "bad") "\t" $1 "\t" "is " tolower($2) }'
    return 0
}

# health_property <drive> <interface> <name>
health_property() {
    busctl --system get-property org.freedesktop.UDisks2 "$1" "org.freedesktop.UDisks2.$2" "$3" 2>/dev/null | cut -d ' ' -f 2-
}

gadget_status() {
    local count name
    IFS=$'\t' read -r count name < <(cached 1800 list_health | awk -F'\t' '
        $1 == "bad" { n++; if (n == 1) name = $2 }
        END { print n + 0 "\t" name }')
    [ "${count:-0}" -eq 0 ] && return
    [ "$count" -eq 1 ] && paint red "$(plain "$name") failing" || paint red "$count failing"
}
