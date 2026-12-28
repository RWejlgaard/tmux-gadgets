. "$ROOT/lib/system.sh"

NAME="Last break"
LABEL="BREAK:"
CATEGORY="Time"
ABOUT="How long ago you last stepped away. A break is when you don't type in tmux for a while."
MENU="Your day so far"
MENU_SIZE=60x18
SETTINGS=(
    "break|A break is at least (minutes)|number|5"
    "from|Show from (minutes)|number|30"
    "warn|Yellow from (minutes)|number|60"
    "crit|Red from (minutes)|number|120"
)

# The state has "<start> <end>" for each time you were at it, the last one first
watch_breaks() {
    local activity start="" end=""
    activity=$(last_activity)
    [ -n "$activity" ] || return
    { read -r start end < "$(state_file)"; } 2>/dev/null
    if [ -z "$start" ] || [ $((activity - end)) -ge $(($(setting break) * 60)) ]; then
        { echo "$activity $activity"; head -n 30 "$(state_file)" 2>/dev/null; } | save_state
    elif [ "$activity" -gt "$end" ]; then
        { echo "$start $activity"; tail -n +2 "$(state_file)"; } | save_state
    fi
}

gadget_status() {
    local start="" end="" minutes
    [ -n "$NO_RECORD" ] || watch_breaks
    { read -r start end < "$(state_file)"; } 2>/dev/null
    # You're having one right now
    [ -n "$start" ] && [ $(($(date +%s) - end)) -lt $(($(setting break) * 60)) ] || return
    minutes=$(((end - start) / 60))
    [ "$minutes" -ge "$(setting from)" ] && paint "$(level "$minutes")" "$(long_duration $((minutes * 60))) ago"
}
