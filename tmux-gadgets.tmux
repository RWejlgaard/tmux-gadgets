#!/usr/bin/env bash

# Entry point, run by TPM or by run-shell in tmux.conf. Puts the gadgets where
# the status bar says #{gadgets}, and binds the mouse and the keys.

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/scripts"

# option <name> <default>
option() {
    local value
    value=$(tmux show-options -gqv "$1")
    echo "${value:-$2}"
}

for name in status-left status-right; do
    value=$(tmux show-options -gv "$name")
    case "$value" in
        *'#{gadgets}'*)
            tmux set-option -g "$name" \
                "${value%%'#{gadgets}'*}#('$SCRIPTS/status.sh')${value#*'#{gadgets}'}"
            # The default length of 10 or 40 only has room for a few gadgets
            case "$(tmux show-options -gv "$name-length")" in
                10|40) tmux set-option -g "$name-length" 200 ;;
            esac
            ;;
    esac
done

# An open menu is the active pane, which would rename the window after it
rename=$(tmux show-options -gwv automatic-rename-format)
case "$rename" in
    *pane_modal_flag*) ;;
    *)
        tmux set-option -g @gadgets-rename-format "$rename"
        tmux set-option -gw automatic-rename-format \
            '#{?pane_modal_flag,#{window_name},#{E:@gadgets-rename-format}}'
        ;;
esac

# Selecting gadgets with the keyboard. Any key that isn't bound here leaves the
# "gadgets" key table, and so the mode.
tmux source-file - <<TMUX
bind-key $(option @gadgets-key g) switch-client -T gadgets \; run-shell "'$SCRIPTS/gadget-select.sh' start '#{client_name}'"
bind-key -T gadgets Left switch-client -T gadgets \; run-shell "'$SCRIPTS/gadget-select.sh' prev '#{client_name}'"
bind-key -T gadgets Right switch-client -T gadgets \; run-shell "'$SCRIPTS/gadget-select.sh' next '#{client_name}'"
bind-key -T gadgets Home switch-client -T gadgets \; run-shell "'$SCRIPTS/gadget-select.sh' first '#{client_name}'"
bind-key -T gadgets End switch-client -T gadgets \; run-shell "'$SCRIPTS/gadget-select.sh' last '#{client_name}'"
bind-key -T gadgets Enter run-shell -b "'$SCRIPTS/gadget-select.sh' open '#{client_name}'"
TMUX

[ "$(option @gadgets-mouse on)" = on ] || exit 0

# Clicking a gadget opens its menu, and clicking elsewhere on the status bar
# closes it. Clicking a window tab still switches to it, as tmux does by default.
#
# SecondClick1 is there because after a click that closed a menu, tmux 3.8 takes
# the next one for the second of a double click, no matter how much later it is.
for table in root gadgets; do
    for click in MouseDown1 SecondClick1; do
        tmux source-file - <<TMUX
bind-key -T $table ${click}Status if-shell -F '#{m/r:^(window|session|pane)\$,#{mouse_status_range}}' {
  run-shell "'$SCRIPTS/gadget-menu.sh' close '#{client_name}'"
  switch-client -t =
} {
  run-shell -b "'$SCRIPTS/gadget-menu.sh' '#{mouse_status_range}' '#{client_name}' '#{mouse_x}'"
}
bind-key -T $table ${click}StatusDefault run-shell -b "'$SCRIPTS/gadget-menu.sh' close '#{client_name}'"
bind-key -T $table ${click}StatusLeft run-shell -b "'$SCRIPTS/gadget-menu.sh' close '#{client_name}'"
bind-key -T $table ${click}StatusRight run-shell -b "'$SCRIPTS/gadget-menu.sh' close '#{client_name}'"
TMUX
    done
done
