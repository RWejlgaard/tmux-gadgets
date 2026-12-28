LIST_ENTER="bring back"
FOOTER="s save   x remove   q close"
LIST_EMPTY="You haven't saved anything yet."

items() {
    local file name time sessions
    # The names have no spaces, see on_item
    for file in "$SAVE_DIR"/*; do
        [ -f "$file" ] || continue
        printf '%s\t%s\t%s\n' "$(file_time "$file")" "${file##*/}" "$(cut -f 1 "$file" | sort -u | tr '\n' ' ')"
    done | sort -rn | while IFS=$'\t' read -r time name sessions; do
        printf '%s\t\t%-20s %-4s ago  %s\n' "$name" "$name" "$(duration $(($(date +%s) - time)))" "$sessions"
    done
}

# Makes the sessions that aren't there. The ones that are stay as they are.
restore() {
    local session window name layout folder last="" last_window="" skip="" made=0 id="" pane=""
    while IFS=$'\t' read -r session window name layout folder; do
        [ -d "$folder" ] || folder=$HOME
        if [ "$session" != "$last" ]; then
            last=$session last_window="" skip=""
            tmux has-session -t "=$session" 2>/dev/null && skip=1
        fi
        [ -n "$skip" ] && continue
        if [ -z "$last_window" ]; then
            id=$(tmux new-session -d -P -F '#{window_id} #{pane_id}' -s "$session" -n "$name" -c "$folder" \
                -x "$(tmux display-message -p '#{window_width}')" -y "$(tmux display-message -p '#{window_height}')") || { skip=1; continue; }
            pane=${id#* } id=${id% *}
            tmux move-window -s "$id" -t "=$session:$window" 2>/dev/null
            made=$((made + 1))
        elif [ "$window" != "$last_window" ]; then
            id=$(tmux new-window -d -P -F '#{window_id} #{pane_id}' -t "=$session:$window" -n "$name" -c "$folder") || continue
            pane=${id#* } id=${id% *}
        else
            # The layout makes room for the next one
            tmux select-layout -t "$id" tiled
            pane=$(tmux split-window -d -P -F '#{pane_id}' -t "$pane" -c "$folder")
        fi >/dev/null 2>&1
        last_window=$window
        # Only fits when all panes are there, so the last time counts
        tmux select-layout -t "$id" "$layout" 2>/dev/null
    done < "$1"
    NOTICE="Brought back $made. Sessions that are open stay as they are."
}

on_choose() {
    restore "$SAVE_DIR/$1"
}

on_item() {
    local name
    case "$1" in
        s)
            ask "Name:" || return
            name=${ANSWER//[^A-Za-z0-9_-]/-}
            save_sessions "$name" && NOTICE="Saved as $name."
            ;;
        x)
            name=${2##*/}
            [ -n "$name" ] && confirm "Remove $name?" && rm -f "${SAVE_DIR:?}/${name:?}"
            ;;
    esac
}

list_menu
