. "$ROOT/lib/system.sh"

NAME="Sudo"
LABEL="SUDO:"
CATEGORY="System"
ABOUT="Shows while sudo works without asking for your password, because you used it a moment ago."
MENU="In which panes, and lock it"
MENU_SIZE=66x14
NEEDS="A function in your shell, see the README"
SETTINGS=(
    "minutes|Sudo asks again after (minutes)|number|5"
)

# Prints "<pane> <seconds left> <window>" for each pane where sudo was used. Asking sudo
# itself would put a line in the system log every time, and it often has a separate answer
# for each terminal.
list_unlocked() {
    tmux list-panes -a -F '#{pane_id} #{?#{@gadgets-sudo},#{@gadgets-sudo},-} #{session_name}:#{window_index} #{window_name}' 2>/dev/null |
        awk -v now="$(date +%s)" -v minutes="$(setting minutes)" '
            $2 ~ /^[0-9]+$/ && now - $2 < minutes * 60 { $2 = minutes * 60 - (now - $2); print }'
}

gadget_status() {
    [ -n "$(list_unlocked)" ] && paint red unlocked
}
