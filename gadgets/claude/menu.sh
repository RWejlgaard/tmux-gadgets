LIST_ENTER="go to it"
LIST_EMPTY="No sessions are running."

# Prints the ones that wait for you first
items() {
    local state
    list_sessions > "$TMP/sessions" 2>/dev/null
    for state in waiting busy idle; do
        awk -F'\t' -v state="$state" -v home="$HOME" '$1 == state {
            colour = state == "waiting" ? 3 : (state == "busy" ? 2 : 8)
            folder = $4
            if (index(folder "/", home "/") == 1) folder = "~" substr(folder, length(home) + 1)
            printf "%s %s\t%s\t%-8s %s  (%s)\n", $2, $3, colour, state, ($5 == "" ? "Session" : $5), folder
        }' "$TMP/sessions"
    done
}

# pane_of <pid>: the pane with the same terminal as the process
pane_of() {
    local tty
    # The ps of busybox doesn't have -A
    tty=$({ ps -A -o pid= -o tty= 2>/dev/null || ps -o pid,tty; } | awk -v pid="$1" '$1 == pid { print $2 }')
    case "$tty" in ''|'?'*) return ;; esac
    tmux list-panes -a -F '#{pane_tty} #{pane_id}' | awk -v tty="/dev/$tty" '$1 == tty { print $2; exit }'
}

on_choose() {
    local pid=${1% *} id=${1#* } pane
    pane=$(pane_of "$pid")
    if [ -n "$pane" ]; then
        tmux switch-client -t "$pane"
        exit 0
    elif [ "$id" != - ]; then
        in_window Claude "$CLAUDE" attach "$id"
    fi
    NOTICE="It isn't in tmux."
}

list_menu
