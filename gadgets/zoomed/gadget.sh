. "$ROOT/lib/system.sh"

NAME="Zoomed pane"
LABEL="ZOOMED:"
CATEGORY="Tmux"
ABOUT="Reminds you that there are panes behind the one you've zoomed in on."
MENU="Which ones, and go there"
MENU_SIZE=66x15

# Prints "<pane> <program> <folder>" for each pane that you don't see
list_hidden() {
    local seen
    [ "$(tmux display-message -p '#{window_zoomed_flag}' 2>/dev/null)" = 1 ] || return
    seen=$(current_pane '#{pane_id}')
    tmux list-panes -F '#{?#{@gadgets-menu},,#{pane_id} #{pane_current_command} #{pane_current_path}}' | grep . | grep -v "^$seen "
}

gadget_status() {
    local count
    count=$(list_hidden | grep -c .)
    [ "$count" -gt 0 ] && paint yellow "$count hidden"
}
