LIST_ENTER="ssh"
FOOTER="r check again   q close"
LIST_EMPTY="Fill in your computers in the settings of this gadget."
[ -n "$(host_list)" ] && LIST_CHECK=all_at_once

items() {
    local host state load cores memory disk colour worst first=1
    while read -r host state load cores memory disk; do
        [ -n "$first" ] && printf '\t\t   %-26s %-12s %-8s %s\n' "" "Load" "Memory" "Disk"
        first=""
        if [ "$state" = down ]; then
            printf '%s\t1\t%-26s no answer\n' "$host" "$host"
            continue
        fi
        worst=$((memory > disk ? memory : disk))
        case "$(level "$worst")" in red) colour=1 ;; yellow) colour=3 ;; *) colour=2 ;; esac
        printf '%s\t%s\t%-26s %-12s %-8s %s\n' "$host" "$colour" "${host:0:26}" "$load of $cores" "$memory%" "$disk%"
    done < <(fleet)
}

on_choose() {
    in_window_wait "${1#*@}" ssh "$1"
}

on_item() {
    [ "$1" = r ] && fleet recheck
}

list_menu
