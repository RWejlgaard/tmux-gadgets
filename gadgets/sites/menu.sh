LIST_ENTER="open"
FOOTER="r check again   q close"
LIST_EMPTY="Fill in your websites in the settings of this gadget."
[ -n "$(setting sites)" ] && LIST_CHECK=all_at_once

items() {
    local state code time address
    while read -r state code time address; do
        if [ "$code" = 000 ]; then
            printf '%s\t1\t%-44s no answer\n' "$address" "$address"
        else
            printf '%s\t%s\t%-44s %s %7s ms\n' "$address" "$([ "$state" = up ] && echo 2 || echo 1)" "$address" "$code" "$time"
        fi
    done < <(sites)
}

on_choose() {
    open_url "$1"
}

on_item() {
    [ "$1" = r ] && sites recheck
}

list_menu
