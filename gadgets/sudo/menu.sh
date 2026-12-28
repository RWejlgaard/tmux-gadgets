LIST_ENTER="go to it"
FOOTER="l lock all   q close"
LIST_EMPTY="Sudo asks for your password."

items() {
    local pane left window
    while read -r pane left window; do
        printf '%s\t1\t%-40s for %s\n' "$pane" "$window" "$(duration "$left")"
    done < <(list_unlocked)
}

on_choose() {
    go_to "$1"
}

on_item() {
    local pane
    [ "$1" = l ] || return
    # Forgets it for all terminals, which doesn't need a password
    act "Locking..." sudo -K || return
    tmux list-panes -a -F '#{pane_id}' | while read -r pane; do
        tmux set-option -pu -t "$pane" @gadgets-sudo
    done
}

list_menu
