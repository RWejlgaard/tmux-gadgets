. "$ROOT/lib/system.sh"

NAME="New ports"
LABEL="NEW PORT:"
CATEGORY="Network"
ABOUT="Flags a port that wasn't open before, until you say it's fine. The ones that are open when you turn this on are."
MENU="Approve them or stop the program"
MENU_SIZE=74x18
NEEDS="ss on Linux, or lsof"
SETTINGS=(
    "local|Also ports only this computer can reach|on,off|off"
)

# Prints the ports that aren't approved, as list_ports does
list_new() {
    local file
    file=$(state_file)
    if [ ! -f "$file" ]; then
        [ -n "$NO_RECORD" ] || list_ports | awk '{ print $1, $3 }' | save_state
        return
    fi
    list_ports | awk -v all="$(setting local)" -v file="$file" '
        BEGIN { while ((getline line < file) > 0) known[line] = 1 }
        ($3 != "this_computer" || all == "on") && !(($1 " " $3) in known)'
}

gadget_status() {
    local port pid address name count=0 first=""
    while read -r port pid address name; do
        count=$((count + 1))
        [ -z "$first" ] && first="$port$([ "$name" != - ] && echo " $name")"
    done < <(list_new)
    [ "$count" -eq 0 ] && return
    [ "$count" -gt 1 ] && first+=" +$((count - 1))"
    paint red "$(plain "$first")"
}
