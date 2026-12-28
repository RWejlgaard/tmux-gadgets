NAME="Memory"
LABEL="RAM:"
CATEGORY="System"
ABOUT="How much memory is in use."
MENU="History and the largest programs"
MENU_SIZE=76x30
SETTINGS=(
    "warn|Yellow from (%)|number|60"
    "crit|Red from (%)|number|85"
)

gadget_status() {
    local percent
    if [ "$OS" = "Darwin" ]; then
        percent=$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/{ print 100 - $2 }')
    else
        percent=$(awk '/MemTotal/{ t = $2 } /MemAvailable/{ a = $2 } END { print int((t - a) * 100 / t) }' /proc/meminfo)
    fi
    [ -z "$percent" ] && return
    record "$percent"
    paint "$(level "$percent")" "$percent%"
}
