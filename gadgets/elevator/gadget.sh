. "$ROOT/lib/fun.sh"

NAME="Elevator"
LABEL="LIFT:"
CATEGORY="Tmux"
ABOUT="Your windows are the floors, and it dings when you arrive."
MENU="Choose a floor"
MENU_SIZE=50x18

# The state has "<session> <floor> <up, down or -> <time>"
gadget_status() {
    local session floor session_before="" floor_before="" way=- time=0 now
    read -r session floor < <(current_pane '#{session_id} #{window_index}')
    [ -n "$floor" ] || return
    now=$(date +%s)
    { read -r session_before floor_before way time < "$(state_file)"; } 2>/dev/null
    if [ "$session $floor" != "$session_before $floor_before" ]; then
        way=- time=0
        if [ "$session" = "$session_before" ]; then
            [ "$floor" -gt "$floor_before" ] && way=up || way=down
            time=$now
        fi
        [ -n "$NO_RECORD" ] || echo "$session $floor $way $time" | save_state
    fi
    case "$way" in up) way="▲ " ;; down) way="▼ " ;; *) way="" ;; esac
    if [ $((now - time)) -lt 5 ]; then paint yellow "$way$floor ding!"; else echo "$way$floor"; fi
}
