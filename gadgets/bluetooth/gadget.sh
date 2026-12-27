NAME="Bluetooth"
ABOUT="Whether Bluetooth is on or off."
MENU="Connect, disconnect and pair devices"
MENU_SIZE=52x20
NEEDS="bluetoothctl on Linux, blueutil on macOS"

gadget_status() {
    local state
    if [ "$OS" = "Darwin" ]; then
        state=$(system_profiler SPBluetoothDataType 2>/dev/null | awk '/State:/{ print $2; exit }')
        [ -z "$state" ] && return
        [ "$state" = "On" ] && state=on || state=off
    else
        state=$(rfkill list bluetooth 2>/dev/null)
        case "$state" in
            '') return ;;
            *"blocked: yes"*) state=off ;;
            *) state=on ;;
        esac
    fi
    if [ "$state" = on ]; then
        echo "BT: $(paint green ON)"
    else
        echo "BT: $(paint red OFF)"
    fi
}
