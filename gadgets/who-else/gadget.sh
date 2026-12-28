. "$ROOT/lib/system.sh"

NAME="Who else"
LABEL="ALSO HERE:"
CATEGORY="System"
ABOUT="Appears when someone else is logged in on this computer, or attached to your tmux."
MENU="Who, from where and since when"
MENU_SIZE=70x14

# Prints "<name> <where> <since>" for each one
list_others() {
    local me
    me=$(id -un)
    # sam  pts/3  2026-12-28 10:12 (192.0.2.4)
    LC_ALL=C who 2>/dev/null | awk -v me="$me" '$1 != me && $1 != "LOGIN" {
        from = $NF ~ /^\(/ ? $NF : $2; gsub(/[()]/, "", from)
        name = $1; $1 = $2 = ""; sub(/ *\(.*/, ""); sub(/^ +/, ""); print name, from, $0 }'
    tmux list-clients -F '#{client_user} tmux:#{client_session}' 2>/dev/null | awk -v me="$me" 'NF == 2 && $1 != me'
}

gadget_status() {
    local names
    names=$(list_others | awk '!seen[$1]++ { out = out (out == "" ? "" : ", ") $1 } END { print out }')
    [ -n "$names" ] && paint yellow "$(plain "$names")"
}
