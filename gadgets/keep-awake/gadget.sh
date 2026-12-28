. "$ROOT/lib/system.sh"

NAME="Keep awake"
LABEL="AWAKE:"
CATEGORY="System"
ABOUT="Keeps your computer from going to sleep, for some hours or until a command is done, and shows that it's on."
MENU="Turn it on and off"
MENU_SIZE=66x18
NEEDS="systemd or elogind on Linux"
SETTINGS=(
    "idle|While it's off|show,hide|show"
)

# The state has "<process> <end, or 0> <text>". Prints it if that process still runs, and
# is still the one that was started here.
awake() {
    local pid="" end="" text=""
    { read -r pid end text < "$(state_file)"; } 2>/dev/null
    [ -n "$pid" ] || return
    # The ps of busybox has no -p. On macOS the process turns into the command it runs, and
    # caffeinate goes on as a child of it.
    { ps -o args= -p "$pid" || tr '\0' ' ' < "/proc/$pid/cmdline"; [ "$OS" != Darwin ] || pgrep -l -P "$pid"; } 2>/dev/null |
        grep -qE 'systemd-inhibit|elogind-inhibit|caffeinate' && echo "$pid $end $text"
}

gadget_status() {
    local pid="" end="" text=""
    read -r pid end text < <(awake)
    if [ -z "$pid" ]; then
        [ "$(setting idle)" = show ] && echo off
    elif [ "$end" = 0 ]; then
        paint yellow "$(plain "$text")"
    else
        paint yellow "$(long_duration $((end - $(date +%s)))) left"
    fi
}
