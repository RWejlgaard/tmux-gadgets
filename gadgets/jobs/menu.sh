LIST_ENTER="go to it"
FOOTER="c clear finished   q close"
LIST_EMPTY="Nothing takes long right now."

items() {
    local id command started finished status now
    now=$(date +%s)
    while read -r id command started finished status; do
        if [ "$finished" = - ]; then
            printf '%s\t8\t%-24s running for %s\n' "$id" "$command" "$(duration $((now - started)))"
        elif [[ "$status" =~ ^[1-9] ]]; then
            printf '%s\t1\t%-24s failed with %s after %s, %s ago\n' "$id" "$command" "$status" "$(duration $((finished - started)))" "$(duration $((now - finished)))"
        else
            printf '%s\t2\t%-24s finished after %s, %s ago\n' "$id" "$command" "$(duration $((finished - started)))" "$(duration $((now - finished)))"
        fi
    done < <(update_jobs)
}

on_choose() {
    go_to "${1%%.*}"
}

on_item() {
    [ "$1" = c ] && awk '$4 == "-"' "$(state_file)" | save_state
}

list_menu
