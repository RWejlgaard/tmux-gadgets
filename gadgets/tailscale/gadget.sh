NAME="Tailscale"
LABEL="TS:"
CATEGORY="Network"
ABOUT="Whether Tailscale is on, and the exit node if you use one. Red when that is offline."
MENU="Choose an exit node, connect to machines, turn it on or off"
NEEDS="tailscale. On Linux, let your user change it with: sudo tailscale set --operator=$USER"

SETTINGS=(
    "exit|Show the exit node|on,off|on"
)

# The app for macOS doesn't put its command in the PATH
TAILSCALE_APP=/Applications/Tailscale.app/Contents/MacOS/Tailscale
TAILSCALE=$(command -v tailscale || echo "$TAILSCALE_APP")
# It crashes when it's run through a link
[ "$(readlink "$TAILSCALE")" = "$TAILSCALE_APP" ] && TAILSCALE=$TAILSCALE_APP

gadget_status() {
    [ -x "$TAILSCALE" ] || return
    local state name online
    state=$(tailscale_state)
    if [ "$state" = on ] && [ "$(setting exit)" = on ]; then
        read -r name online < <(list_machines | awk '$4 == "current" { print $2, $3; exit }')
    fi
    if [ -n "$name" ]; then
        [ "${#name}" -gt 20 ] && name="${name:0:19}…"
        [ "$online" = online ] && paint green "$name" || paint red "$name"
    elif [ "$state" = on ]; then paint green ON
    elif [ "$state" = login ]; then paint yellow LOGIN
    else paint red OFF
    fi
}

# Prints on, off, or login if it's waiting for that
tailscale_state() {
    local output
    if output=$("$TAILSCALE" status 2>&1); then
        echo on
        return
    fi
    case "$output" in
        *"Logged out"*|*"Log in at"*|*NeedsLogin*) echo login ;;
        *) echo off ;;
    esac
}

# Prints "<address> <name> <online|offline> <current|exit|->" for each machine, this
# one first. The last word is about being an exit node.
list_machines() {
    "$TAILSCALE" status 2>/dev/null | awk '
        # These end up in commands, so accept nothing else
        $1 !~ /^[0-9a-f.:]+$/ || $2 !~ /^[A-Za-z0-9][A-Za-z0-9._-]*$/ { next }
        {
            online = /[ ;]offline/ ? "offline" : "online"
            node = /; offers exit node/ ? "exit" : (/; exit node/ ? "current" : "-")
            print $1, $2, online, node
        }'
}

# How many machines fit in a menu with this many other lines, because tmux won't open
# one that is taller than the client
menu_room() {
    local height
    height=$(tmux display-message -c "$CLIENT" -p '#{client_height}')
    echo $((height - 3 - $1))
}
