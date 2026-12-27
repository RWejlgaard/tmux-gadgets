#!/usr/bin/env bash

# Opens the menu of a gadget. Called by the bindings in tmux-gadgets.tmux and by
# gadget-select.sh:
#   gadget-menu.sh <gadget> <client> [column]
# Without a column, or with -, the menu is centred. Anything that isn't a gadget
# only closes the menu that is open, if any.
#
# Gadgets use this to open another of their scripts, see open_script:
#   gadget-menu.sh <gadget>:<script> <client> <column> <width>x<height> [argument...]

. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

target=$1
client=$2
x=${3#-}
size=$4

# Clicks on the status bar don't count as outside the pane, so tmux leaves it
# open. Prints the gadget whose menu was closed.
close_open_menu() {
    local pane name
    while read -r pane name; do
        [ -n "$name" ] && tmux kill-pane -t "$pane" && echo "$name"
    done < <(tmux list-panes -s -t "$(tmux display-message -c "$client" -p '#{session_id}')" \
        -F '#{pane_id} #{@gadgets-menu}')
}

# popup <width> <height> <command>
popup() {
    local width=$1 height=$2 command=$3 pane id max_width max_height left
    read -r pane max_width max_height < <(tmux display-message -c "$client" -p \
        '#{pane_id} #{window_width} #{window_height}')
    # tmux won't open anything that is larger than the window
    [ "$width" -gt "$max_width" ] && width=$max_width
    [ "$height" -gt "$max_height" ] && height=$max_height
    left=${x:-$(((max_width - width) / 2))}
    [ "$left" -gt $((max_width - width)) ] && left=$((max_width - width))

    # A modal pane can close when clicked outside, which a popup can't. Needs
    # tmux 3.8.
    if tmux list-commands new-pane 2>/dev/null | grep -q '\[-[A-Za-z]*C[A-Za-z]*O'; then
        id=$(tmux new-pane -O -C -D -K -P -F '#{pane_id}' -t "$pane" \
            -x "$width" -y "$height" -X "$left" -Y $((max_height - height)) "$command") &&
            tmux set-option -p -t "$id" @gadgets-menu "$target"
    else
        tmux display-popup -c "$client" -E -x "$left" -y S -w "$width" -h "$height" "$command"
    fi
}

# The settings get a window of their own, one per session
open_settings() {
    local session window
    session=$(tmux display-message -c "$client" -p '#{session_id}')
    window=$(tmux list-windows -t "$session" -F '#{?#{@gadgets-settings},#{window_id},}' | grep -m1 .)
    if [ -n "$window" ]; then
        tmux select-window -t "$session:$window"
    else
        window=$(tmux new-window -P -F '#{window_id}' -t "$session:" -n "Gadget settings" "'$ROOT/scripts/settings.sh'")
        tmux set-option -w -t "$window" @gadgets-settings 1
    fi
}

closed=$(close_open_menu)
# Clicking the same gadget again closes its menu
[ "$closed" = "$target" ] && exit 0

if [ "$target" = settings ]; then
    open_settings
elif [[ "$target" = *:* ]]; then
    popup "${size%x*}" "${size#*x}" "'$ROOT/scripts/run.sh' ${target%%:*} ${target#*:} ${*:5}"
elif load_gadget "$target"; then
    if [ -f "$GADGET_DIR/open.sh" ]; then
        "$ROOT/scripts/run.sh" "$target" open "$client" "${x:--}"
    elif [ -f "$GADGET_DIR/menu.sh" ]; then
        popup "${MENU_SIZE%x*}" "${MENU_SIZE#*x}" "'$ROOT/scripts/run.sh' $target menu"
    fi
fi

# run-shell would otherwise report the exit status of a dismissed popup
exit 0
