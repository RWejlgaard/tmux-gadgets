. "$ROOT/lib/system.sh"

NAME="Synchronized panes"
LABEL="SYNC:"
CATEGORY="Tmux"
ABOUT="A loud warning while what you type goes to all panes of the window."
MENU="Which panes, and turn it off"
MENU_SIZE=66x15

# Prints "<pane> <program> <folder>" for the panes that get what you type
list_synchronized() {
    tmux list-panes -F '#{?#{&&:#{pane_synchronized},#{?#{@gadgets-menu},0,1}},#{pane_id} #{pane_current_command} #{pane_current_path},}' 2>/dev/null | grep .
}

gadget_status() {
    local count
    count=$(list_synchronized | grep -c .)
    [ "$count" -gt 1 ] && echo "#[fg=white,bg=red,bold] TYPING IN $count PANES #[fg=default,bg=default,nobold]"
}
