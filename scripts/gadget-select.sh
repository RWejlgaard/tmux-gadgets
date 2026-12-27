#!/usr/bin/env bash

# Keyboard selection of status bar gadgets, for when there is no mouse. Called
# by the bindings of the "gadgets" key table in tmux-gadgets.tmux:
#   gadget-select.sh <start|next|prev|first|last|open> <client>
# The selection is kept in the session option @gadgets-selected, which status.sh
# uses to highlight the gadget.

. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

action=$1
client=$2
session=$(tmux display-message -c "$client" -p '#{session_id}')
selected=$(tmux show-options -qv -t "$session" @gadgets-selected)

# The gadgets on the status bar and their widths, written by status.sh
names=() widths=()
while read -r name width _; do
    names+=("$name")
    widths+=("$width")
done 2>/dev/null < "$STATE_DIR/visible"
# status.sh shows the settings after the others while selecting
names+=(settings)
count=${#names[@]}

# A gadget can disappear while it's selected, like emerge when it finishes
index=-1
for ((i = 0; i < count; i++)); do
    [ "${names[$i]}" = "$selected" ] && index=$i
done

# Column where the selected gadget starts, counted back from the right edge.
# Prints nothing if the gadgets aren't in status-right, which centres the menu.
gadget_column() {
    local column after i
    column=$(tmux display-message -c "$client" -p '#{client_width}')
    after=$(tmux show-options -gv status-right)
    case "$after" in *"$ROOT/scripts/status.sh"*) ;; *) return ;; esac
    # Whatever status-right shows after the gadgets
    after=${after#*"$ROOT/scripts/status.sh"}
    after=$(tmux display-message -c "$client" -p "x${after#*)}")
    column=$((column - ${#after} + 1))
    # The settings are gone by the time a menu opens
    for ((i = count - 2; i >= index; i--)); do
        column=$((column - widths[i]))
        [ "$i" -lt $((count - 2)) ] && column=$((column - 3))
    done
    [ "$column" -lt 0 ] && column=0
    echo "$column"
}

case "$action" in
    start) [ "$index" -lt 0 ] && index=0 ;;
    next)  index=$(((index + 1) % count)) ;;
    prev)  [ "$index" -le 0 ] && index=$count; index=$((index - 1)) ;;
    first) index=0 ;;
    last)  index=$((count - 1)) ;;
    open)
        [ "$index" -ge 0 ] && "$ROOT/scripts/gadget-menu.sh" "$selected" "$client" "$(gadget_column)"
        exit 0
        ;;
esac
tmux set-option -t "$session" @gadgets-selected "${names[$index]}"
