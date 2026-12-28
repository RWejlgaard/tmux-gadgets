LIST_ENTER="use it"
LIST_EMPTY="kubectl has no contexts."

items() {
    local state context namespace colour
    while IFS=$'\t' read -r state context namespace; do
        colour=""
        [ "$state" = current ] && colour=2
        is_red "$context" && [ "$state" = current ] && colour=1
        printf '%s\t%s\t%-44s %s\n' "$context" "$colour" "${context:0:44}" "$namespace"
    done < <(list_contexts 2>/dev/null)
}

on_choose() {
    is_red "$1" && { confirm "Really use $1?" || return; }
    act "Switching..." kubectl config use-context "$1"
    recheck 5 list_contexts
}

list_menu
