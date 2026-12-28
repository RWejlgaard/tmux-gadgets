LIST_ENTER=""
FOOTER="x stop   q close"
LIST_EMPTY="No program has been busy for that long."

items() {
    local pid percent since name
    while read -r pid percent since name; do
        printf '%s %s\t1\t%-28s %5s%%  for %-5s process %s\n' "$pid" "$name" "${name:0:28}" "$percent" "$(duration $(($(date +%s) - since)))" "$pid"
    done < <(list_runaways)
}

on_item() {
    [ "$1" = x ] && [ -n "$2" ] || return
    confirm "Stop ${2#* }?" && act "Stopping ${2#* }..." kill "${2%% *}" && NOTICE="Asked ${2#* } to stop."
}

list_menu
