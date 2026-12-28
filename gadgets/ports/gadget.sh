. "$ROOT/lib/system.sh"

NAME="Ports"
LABEL="PORTS:"
CATEGORY="Development"
ABOUT="TCP ports that your own programs listen on, such as a development server."
MENU="Everything that is listening, open it in the browser or stop it"
MENU_SIZE=70x22
NEEDS="ss on Linux, or lsof"
SETTINGS=(
    "below|Only show ports below|number|32768"
    "max|Show at most|number|3"
)

gadget_status() {
    local ports
    ports=$(list_ports | awk -v below="$(setting below)" -v max="$(setting max)" '
        $2 != "-" && $1 < below + 0 && !seen[$1]++ { if (++n <= max) out = out (n > 1 ? " " : "") $1 }
        END { if (n) print out (n > max ? (max > 0 ? " +" : "") n - max : "") }')
    [ -z "$ports" ] && return
    paint green "$ports"
}
