. "$ROOT/lib/system.sh"

NAME="Bells"
LABEL="BELL:"
CATEGORY="Tmux"
ABOUT="Windows in all sessions that rang the bell, or got new output if you watch them for that."
MENU="Go to a window, and choose which ones to watch"
MENU_SIZE=70x20

gadget_status() {
    local windows count
    windows=$(tmux list-windows -a -F '#{?#{||:#{window_bell_flag},#{||:#{window_activity_flag},#{window_silence_flag}}},#{session_name}:#{window_index},}' 2>/dev/null | grep .)
    [ -z "$windows" ] && return
    count=$(printf '%s\n' "$windows" | grep -c .)
    windows=$(plain "$(printf '%s\n' "$windows" | head -n 3 | tr '\n' ' ')")
    windows=${windows% }
    [ "$count" -gt 3 ] && windows+=" +$((count - 3))"
    paint yellow "$windows"
}
