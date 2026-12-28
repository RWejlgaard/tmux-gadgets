. "$ROOT/lib/system.sh"

NAME="Nested tmux"
CATEGORY="Tmux"
ABOUT="Tells that this tmux runs inside another one, or that there's one inside this pane."
MENU="Which of them gets your keys"
MENU_SIZE=66x13

# Prints inner, outer or nothing
nesting() {
    # The terminal of the client is what the other tmux says it is
    if tmux list-clients -F '#{client_termname}' 2>/dev/null | grep -qE '^(tmux|screen)'; then
        echo inner
    elif [ "$(current_pane '#{pane_current_command}')" = tmux ]; then
        echo outer
    fi
}

gadget_status() {
    local which
    which=$(nesting)
    [ -n "$which" ] && paint yellow "$(printf '%s' "$which" | tr '[:lower:]' '[:upper:]'): $(plain "$(uname -n | cut -d . -f 1)")"
}
