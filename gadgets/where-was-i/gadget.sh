. "$ROOT/lib/system.sh"

NAME="Where was I"
LABEL="BEFORE:"
CATEGORY="Tmux"
ABOUT="When you come back after an hour, it reminds you what you were doing."
MENU="The last times, and go there"
MENU_SIZE=76x14
SETTINGS=(
    "away|After being away for (minutes)|number|60"
    "show|Show for (minutes)|number|15"
)

# Remembers what you're looking at, as "<time> <pane> <text>". If the time before that is
# long ago, what it says goes to the list of what you were doing.
watch_activity() {
    local activity last="" pane="" text=""
    activity=$(last_activity)
    [ -n "$activity" ] || return
    { read -r last pane text < "$(state_file)"; } 2>/dev/null
    if [ -n "$last" ] && [ $((activity - last)) -ge $(($(setting away) * 60)) ]; then
        { echo "$activity $last $pane $text"; head -n 9 "$(state_file before)" 2>/dev/null; } | save_state before
    fi
    # While you're away nothing changes
    [ $(($(date +%s) - activity)) -lt 60 ] || return
    text=$(current_pane '#{pane_id} #{session_name}:#{window_index} #{pane_current_command} #{b:pane_current_path}') &&
        echo "$activity $text" | save_state
}

gadget_status() {
    local back="" text=""
    [ -n "$NO_RECORD" ] || watch_activity
    { read -r back _ _ text < "$(state_file before)"; } 2>/dev/null
    [ -n "$back" ] && [ $(($(date +%s) - back)) -lt $(($(setting show) * 60)) ] && paint yellow "$(plain "$text")"
}
