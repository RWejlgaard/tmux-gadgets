. "$ROOT/lib/system.sh"

NAME="Copy mode"
CATEGORY="Tmux"
ABOUT="Tells why your terminal looks frozen: you've scrolled back."
MENU="Go back to the end"
MENU_SIZE=64x12

# Prints "<pane> <lines back>" if the pane is in a mode of tmux
scrolled() {
    current_pane '#{pane_id} #{?pane_in_mode,#{?scroll_position,#{scroll_position},0},-}' | grep -v -- '-$'
}

gadget_status() {
    local back=""
    read -r _ back < <(scrolled)
    [ -z "$back" ] && return
    if [ "$back" -gt 0 ]; then paint yellow "SCROLLED BACK $back lines"; else paint yellow "COPY MODE"; fi
}
