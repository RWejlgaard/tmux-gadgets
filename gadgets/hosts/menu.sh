LIST_ENTER="ssh"
LIST_EMPTY="Checking..."
[ -n "$(host_list)" ] || LIST_EMPTY="Fill in your hosts in the settings of this gadget."
FOOTER="r check again   q close"

items() {
    local host state time
    while read -r host state time; do
        if [ "$state" = up ]; then
            printf '%s\t2\t%-36s %s\n' "$host" "$host" "${time:+$time ms}"
        else
            printf '%s\t1\t%-36s %s\n' "$host" "$host" "down"
        fi
    done < <(hosts_state)
}

on_choose() {
    local host=$1
    # A port is what to check, and likely not the one of SSH
    [[ "$host" =~ ^([^:]+):[0-9]+$ ]] && host=${BASH_REMATCH[1]}
    in_window_wait "${host#*@}" ssh "$host"
}

on_item() {
    local -a hosts=()
    local host
    [ "$1" = r ] || return
    while read -r host; do hosts+=("$host"); done < <(host_list)
    [ "${#hosts[@]}" -eq 0 ] && return
    recheck "$(setting every)" all_at_once check_host "${hosts[@]}"
    NOTICE="Checking..."
}

list_menu
