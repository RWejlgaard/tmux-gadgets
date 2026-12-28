. "$ROOT/lib/system.sh"

NAME="Forgotten windows"
LABEL="FORGOTTEN:"
CATEGORY="Tmux"
ABOUT="Windows that nothing happened in for days."
MENU="What still runs in them, go there or close them"
MENU_SIZE=76x20
SETTINGS=(
    "days|Forgotten after (days)|number|3"
)

# Prints "<window id> <seconds since something happened> <session:number> <program> <name>",
# the longest ago first
list_forgotten() {
    tmux list-windows -a -F '#{window_id} #{window_activity} #{session_name}:#{window_index} #{pane_current_command} #{window_name}' 2>/dev/null |
        awk -v now="$(date +%s)" -v days="$(setting days)" '
            now - $2 >= days * 86400 { $2 = now - $2; print }' | sort -k 2,2nr
}

gadget_status() {
    local count
    count=$(list_forgotten | grep -c .)
    [ "$count" -eq 0 ] && return
    [ "$count" -eq 1 ] && paint yellow "1 window" || paint yellow "$count windows"
}
