LIST_ENTER="mount/unmount"
FOOTER="o open   e eject   q close"
LIST_EMPTY="No drives are plugged in."

# Sets DEVICE, DRIVE, TYPE, DRIVE_NAME and MOUNT
look_up() {
    IFS=$'\t' read -r DEVICE DRIVE _ TYPE DRIVE_NAME MOUNT < <(list_drives | awk -F'\t' -v device="$1" '$1 == device')
    [ -n "$DEVICE" ]
}

items() {
    local device drive size type name mount colour space
    while IFS=$'\t' read -r device drive size type name mount; do
        colour=8 space=$type
        if [ "$mount" != - ]; then
            colour=2
            space=$(df -Pk "$mount" 2>/dev/null | awk 'NR == 2 { printf "%.1fG free", $4 / 1048576 }')
        else
            mount=""
        fi
        printf '%s\t%s\t%-18s %7s  %-13s %s\n' "$device" "$colour" "${name:0:18}" "$size" "$space" "$mount"
    done < <(list_drives)
}

# on_drive <mount|unmount> <device>
on_drive() {
    if [ "$OS" = "Darwin" ]; then
        diskutil "$1" "$2"
    else
        udisksctl "$1" --no-user-interaction --block-device "$2"
    fi
}

# Unmounts everything on the drive, and turns it off so that it's safe to take out
eject() {
    local device drive mount type rest
    if [ "$OS" = "Darwin" ]; then
        diskutil eject "$1"
        return
    fi
    while IFS=$'\t' read -r device drive _ type _ mount; do
        [ "$drive" = "$1" ] || continue
        if [ "$mount" != - ]; then
            on_drive unmount "$device" || return 1
        fi
        # An encrypted one that is open has another device inside of it
        rest=$(lsblk -no PKNAME,TYPE "$device" 2>/dev/null | awk '$2 == "crypt" { print $1; exit }')
        [ -z "$rest" ] || udisksctl lock --no-user-interaction --block-device "/dev/$rest" || return 1
    done < <(list_drives)
    udisksctl power-off --no-user-interaction --block-device "$1"
}

usable() {
    [ "$OS" = "Darwin" ] || command -v udisksctl >/dev/null 2>&1 && return
    NOTICE="Install udisks2 first."
    return 1
}

on_choose() {
    usable && look_up "$1" || return
    if [ "$TYPE" = locked ]; then
        # It asks for the password
        printf '%s[2J%s[H\n  ' "$ESC" "$ESC"
        udisksctl unlock --block-device "$DEVICE" || sleep 2
    elif [ "$MOUNT" = - ]; then
        act "Mounting $DRIVE_NAME..." on_drive mount "$DEVICE"
    else
        act "Unmounting $DRIVE_NAME..." on_drive unmount "$DEVICE" && NOTICE="$DRIVE_NAME is unmounted."
    fi
}

on_item() {
    [ -n "$2" ] && look_up "$2" || return
    case "$1" in
        o)
            if [ "$MOUNT" = - ]; then
                NOTICE="Mount it first."
            else
                tmux new-window -n "$(plain "$DRIVE_NAME")" -c "$MOUNT"
                exit 0
            fi
            ;;
        e) usable && act "Ejecting $DRIVE_NAME..." eject "$DRIVE" && NOTICE="You can take it out." ;;
    esac
}

list_menu
