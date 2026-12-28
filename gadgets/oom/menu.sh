LIST_ENTER=""
FOOTER="c clear   q close"
LIST_EMPTY="Nothing was stopped."
LIST_CHECK=list_killed

items() {
    local time name
    while read -r time name; do
        printf '%s %s\t1\t%-30s %s ago\n' "$time" "$name" "$name" "$(long_duration $(($(date +%s) - time)))"
    done < <(killed)
}

on_item() {
    [ "$1" = c ] && date +%s | save_state
}

list_menu
