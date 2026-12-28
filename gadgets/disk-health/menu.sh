LIST_ENTER=""
FOOTER="r check again   q close"
LIST_EMPTY="No drive says anything about its health."
LIST_CHECK=list_health

items() {
    local state name text
    while IFS=$'\t' read -r state name text; do
        printf '%s\t%s\t%-32s %s\n' "$name" "$([ "$state" = ok ] && echo 2 || echo 1)" "${name:0:32}" "$text"
    done < <(cached 1800 list_health)
}

on_item() {
    [ "$1" = r ] && recheck 1800 list_health
}

list_menu
