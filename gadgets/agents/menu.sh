LIST_ENTER="go to it"
LIST_EMPTY="There are no agents in your panes."

items() {
    local state pane name window path colour tilde="~"
    # The ones that wait for you first
    while read -r state pane name window path; do
        case "$state" in waiting) colour=3 ;; busy) colour=2 ;; *) colour=8 ;; esac
        printf '%s\t%s\t%-8s %-14s %-14s %s\n' "$pane" "$colour" "$state" "$name" "$window" "${path/#"$HOME"/$tilde}"
    done < <(list_agents | awk '{ print ($1 == "waiting" ? 0 : ($1 == "busy" ? 1 : 2)), $0 }' | sort -s -n -k 1,1 | cut -d ' ' -f 2-)
}

on_choose() {
    go_to "$1"
}

list_menu
