NAME="Disk"
LABEL="DSK:"
CATEGORY="System"
ABOUT="How full the root filesystem is."
MENU="History and free space per filesystem"
MENU_SIZE=76x24
SETTINGS=(
    "warn|Yellow from (%)|number|70"
    "crit|Red from (%)|number|90"
)

gadget_status() {
    local used percent
    read -r used percent <<< "$(df -Pk / | awk 'NR == 2 { print $3 / 1048576, $5 + 0 }')"
    [ -z "$percent" ] && return
    record "$used"
    paint "$(level "$percent")" "$percent%"
}
