. "$ROOT/lib/system.sh"

NAME="Saved sessions"
LABEL="SAVED:"
CATEGORY="Tmux"
ABOUT="Keeps the windows, panes and folders of your sessions, for after a restart. The programs in them aren't started again."
MENU="Save, bring back and remove"
MENU_SIZE=70x18
SETTINGS=(
    "every|Save by itself every (minutes, 0 for never)|number|0"
    "warn|Yellow after (hours)|number|24"
)

# A file for each save, with a line for each pane:
# <session> <tab> <window> <tab> <name of the window> <tab> <layout> <tab> <folder>
SAVE_DIR="$STATE_DIR/data/sessions"

# save_sessions <name>
save_sessions() {
    mkdir -p "$SAVE_DIR" || return 1
    # Not the panes with a menu in them, which float
    tmux list-panes -a -F "#{?#{@gadgets-menu},,#{session_name}"$'\t'"#{window_index}"$'\t'"#{window_name}"$'\t'"#{window_layout}"$'\t'"#{pane_current_path}}" |
        grep . > "$SAVE_DIR/.new" && mv "$SAVE_DIR/.new" "$SAVE_DIR/$1"
}

last_save() {
    local file newest=""
    for file in "$SAVE_DIR"/*; do
        [ -f "$file" ] && { [ -z "$newest" ] || [ "$file" -nt "$newest" ]; } && newest=$file
    done
    [ -n "$newest" ] && file_time "$newest"
}

gadget_status() {
    local time age=0 every
    time=$(last_save)
    [ -n "$time" ] && age=$(($(date +%s) - time))
    every=$(setting every)
    if [ "$every" -gt 0 ] && [ -z "$NO_RECORD" ] && { [ -z "$time" ] || [ "$age" -ge $((every * 60)) ]; }; then
        save_sessions automatic && time=now age=0
    fi
    if [ -z "$time" ]; then echo never
    elif [ "$age" -ge $(($(setting warn) * 3600)) ]; then paint yellow "$(duration "$age") ago"
    else echo "$(duration "$age") ago"; fi
}
