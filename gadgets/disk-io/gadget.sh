. "$ROOT/lib/system.sh"

NAME="Disk activity"
LABEL="IO:"
CATEGORY="System"
ABOUT="How much is read from and written to your drives per second."
MENU="History, and the programs that read and write the most"
MENU_SIZE=76x26

# Prints "<bytes read> <bytes written>" of all drives since they came up
read_counters() {
    if [ "$OS" = "Darwin" ]; then
        ioreg -r -w 0 -c IOBlockStorageDriver 2>/dev/null | awk '
            match($0, /"Bytes \(Read\)"=[0-9]+/) { r += substr($0, RSTART + 15, RLENGTH - 15) }
            match($0, /"Bytes \(Write\)"=[0-9]+/) { w += substr($0, RSTART + 16, RLENGTH - 16) }
            END { if (NR) printf "%.0f %.0f\n", r, w }'
    else
        # Whole drives only: not their partitions, or what is on top of them
        awk 'system("test -e /sys/block/" $3 "/device") == 0 { r += $6; w += $10; n++ }
            END { if (n) printf "%.0f %.0f\n", r * 512, w * 512 }' /proc/diskstats 2>/dev/null
    fi
}

gadget_status() {
    local bytes_read written reading="" writing=""
    read -r bytes_read written < <(read_counters)
    [ -z "$written" ] && return
    read -r reading writing < <(rates "$bytes_read" "$written")
    [ -z "$writing" ] && return
    record "$(((reading + writing) / 1048576))"
    echo "R $(human "$reading") W $(human "$writing")"
}
