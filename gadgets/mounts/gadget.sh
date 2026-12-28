NAME="Drives"
LABEL="USB:"
CATEGORY="Hardware"
ABOUT="USB sticks, memory cards and other drives you can take out. Green while they're in use."
MENU="Mount, open, unmount and eject them"
MENU_SIZE=76x18
NEEDS="lsblk and udisksctl (udisks2) on Linux"

# Prints a line for each filesystem on a removable drive, with tabs between:
#   <device> <drive> <size> <type> <name> <folder it's mounted on>
# The type is locked for an encrypted one that has to be opened first, and - stands
# for something empty.
list_drives() {
    if [ "$OS" = "Darwin" ]; then
        list_drives_macos
        return
    fi
    command -v lsblk >/dev/null 2>&1 || return
    lsblk -Pno PATH,KNAME,PKNAME,LABEL,SIZE,RM,HOTPLUG,TYPE,FSTYPE,MOUNTPOINT,MODEL 2>/dev/null | awk '
        function get(key, value) {
            if (!match(" " $0, " " key "=\"[^\"]*\"")) return ""
            value = substr(" " $0, RSTART + length(key) + 3, RLENGTH - length(key) - 4)
            return value
        }
        {
            name = get("KNAME"); parent = get("PKNAME"); type = get("FSTYPE")
            # What is on a removable drive is removable too, like an opened LUKS partition
            if (get("RM") == 1 || get("HOTPLUG") == 1 || (parent in drive)) {
                drive[name] = (parent in drive) ? drive[parent] : get("PATH")
                if (!(parent in drive)) model[drive[name]] = get("MODEL")
            } else next
            if (parent in locked) opened[parent] = 1
            if (type == "" || type == "swap" || type ~ /_member$/) next
            if (type == "crypto_LUKS") { type = "locked"; locked[name] = 1 }
            label = get("LABEL")
            if (label == "") label = model[drive[name]]
            if (label == "") label = name
            mount = get("MOUNTPOINT")
            order[++n] = name
            line[name] = get("PATH") "\t" drive[name] "\t" get("SIZE") "\t" type "\t" label "\t" (mount == "" ? "-" : mount)
        }
        END { for (i = 1; i <= n; i++) if (!(order[i] in opened)) print line[order[i]] }'
}

list_drives_macos() {
    local disk
    # The last column has the name, like disk4s1. A drive itself has no number at the end.
    for disk in $(diskutil list external 2>/dev/null | awk '$NF ~ /^disk[0-9]+s[0-9]+$/ { print $NF }'); do
        diskutil info "$disk" 2>/dev/null | awk -F': +' '
            { sub(/^ +/, "", $1) }
            $1 == "Device Node" { device = $2 }
            $1 == "Part of Whole" { drive = "/dev/" $2 }
            $1 == "Volume Name" { name = $2 }
            $1 == "Mount Point" { mount = $2 }
            $1 == "Type (Bundle)" { type = $2 }
            $1 == "Protocol" { protocol = $2 }
            $1 == "Disk Size" || $1 == "Volume Total Space" { size = $2; sub(/ \(.*/, "", size); sub(/ /, "", size) }
            END {
                # Such as the simulators of Xcode
                if (protocol == "Disk Image") exit
                # Without a type it is a part for the system itself
                if (device == "" || type == "" || name ~ /^Not applicable/ || name == "EFI") exit
                printf "%s\t%s\t%s\t%s\t%s\t%s\n", device, drive, (size == "" ? "-" : size), type, (name == "" ? "Untitled" : name), (mount == "" ? "-" : mount)
            }'
    done
}

drives() {
    # Asking about each one takes a while on macOS
    if [ "$OS" = "Darwin" ]; then cached 10 list_drives; else list_drives; fi
}

gadget_status() {
    local device drive size type name mount count=0 colour=default first=""
    while IFS=$'\t' read -r device drive size type name mount; do
        count=$((count + 1))
        [ -z "$first" ] && first=$name
        [ "$mount" != - ] && colour=green
    done < <(drives)
    [ "$count" -eq 0 ] && return
    [ "${#first}" -gt 16 ] && first="${first:0:15}…"
    first=$(plain "$first")
    [ "$count" -gt 1 ] && first+=" +$((count - 1))"
    paint "$colour" "$first"
}
