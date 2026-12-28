. "$ROOT/lib/fun.sh"

NAME="Ghost"
CATEGORY="Fun"
ABOUT="After midnight, a pane that you closed haunts the status bar."
MENU="Who has passed away"
MENU_SIZE=52x18
SETTINGS=(
    "until|Until (hour)|number|5"
)

# Keeps the panes that there are, and "<time> <program>" for the ones that have gone
watch_panes() {
    local now
    now=$(tmux list-panes -a -F '#{?#{@gadgets-menu},,#{pane_id} #{pane_current_command}}' 2>/dev/null | grep .)
    [ -n "$now" ] || return
    {
        awk -v now="$(date +%s)" 'NR == FNR { alive[$1] = 1; next } !($1 in alive) { print now, $2 }' <(printf '%s\n' "$now") "$(state_file)" 2>/dev/null
        head -n 40 "$(state_file gone)" 2>/dev/null
    } | save_state gone
    printf '%s\n' "$now" | save_state
}

# The ones of the last day
list_ghosts() {
    awk -v now="$(date +%s)" 'now - $1 < 86400' "$(state_file gone)" 2>/dev/null
}

gadget_status() {
    local name count list hour
    [ -n "$NO_RECORD" ] || watch_panes
    hour=$(date +%H)
    [ "$((10#$hour))" -lt "$(setting until)" ] || return
    list=$(list_ghosts)
    [ -n "$list" ] || return
    count=$(printf '%s\n' "$list" | grep -c .)
    name=$(printf '%s\n' "$list" | sed -n "$(($(date +%s) / 60 % count + 1))p")
    paint colour250 "~(o o)~ $(plain "${name#* }")..."
}
