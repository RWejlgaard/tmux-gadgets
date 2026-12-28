. "$ROOT/lib/system.sh"

NAME="VPN"
LABEL="VPN:"
CATEGORY="Network"
ABOUT="Which WireGuard tunnel or other VPN is up, and whether the other end still answers. Tailscale has a gadget of its own."
MENU="Turn them on and off"
MENU_SIZE=60x16
NEEDS="ip or NetworkManager on Linux"
SETTINGS=(
    "ping|Address on the other side to try|text|"
)

# Prints "<up|down> <where it's from> <name>" for each one
list_tunnels() {
    local active=" " name type state
    if [ "$OS" = "Darwin" ]; then
        # * (Connected)      ID VPN (com.wireguard.macos) "Office"     [VPN:...]
        scutil --nc list 2>/dev/null | awk '/^\*/ && !/\(io\.tailscale\./ && match($0, /"[^"]*"/) {
            print (/\(Connected\)/ ? "up" : "down"), "macos", substr($0, RSTART + 1, RLENGTH - 2) }'
        return
    fi
    if has nmcli; then
        # The name comes last, because it can have a colon in it
        while IFS=: read -r type state name; do
            case "$type" in wireguard|vpn) ;; *) continue ;; esac
            active+="$name "
            echo "$([ "$state" = activated ] && echo up || echo down) nm $name"
        done < <(LC_ALL=C nmcli -t -e no -f TYPE,STATE,NAME connection show 2>/dev/null)
    fi
    ip -o link show type wireguard 2>/dev/null | awk -F ': ' '{ print $2 }' | while read -r name; do
        case "$active" in *" $name "*) ;; *) echo "up wg $name" ;; esac
    done
}

# Prints yes or no
other_end() {
    LC_ALL=C ping -n -c 2 "$1" 2>/dev/null | grep -q 'min/avg/max' && echo yes || echo no
}

gadget_status() {
    local names answers=yes address
    names=$(list_tunnels | awk '$1 == "up" { $1 = $2 = ""; sub(/^ +/, ""); out = out (out == "" ? "" : ", ") $0 } END { print out }')
    [ -z "$names" ] && return
    address=$(setting ping)
    [[ "$address" =~ ^[A-Za-z0-9:][A-Za-z0-9.:_-]*$ ]] && answers=$(cached 30 other_end "$address")
    names=$(plain "$names")
    [ "$answers" = no ] && paint red "$names, no answer" || paint green "$names"
}
