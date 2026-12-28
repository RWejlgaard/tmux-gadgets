FOOTER="Enter go to the end   q close"

draw() {
    local back=""
    read -r _ back < <(scrolled)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if [ -z "$back" ]; then
        printf '  You are at the end.\n'
        return
    fi
    printf '  You are looking at %s lines ago. The program goes on, but\n  you do not see it until you leave copy mode with q.\n' "$back"
}

on_key() {
    local pane=""
    [ "$1" = Enter ] || return
    read -r pane _ < <(scrolled)
    [ -n "$pane" ] && tmux send-keys -t "$pane" -X cancel
    exit 0
}

ui_loop
