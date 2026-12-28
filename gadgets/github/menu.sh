LIST_ENTER="open"
FOOTER="r check again   q close"
LIST_EMPTY="Nothing waits for you."
LIST_CHECK=list_pulls

items() {
    local kind url repo title before="" heading
    while IFS=$'\t' read -r kind url repo title; do
        [ "$kind" = review ] && heading="Waiting for your review" || heading="Yours, with a check that failed"
        [ "$kind" = "$before" ] || printf '\t\t%s\n' "$heading"
        before=$kind
        printf '%s %s\t%s\t%-28s %s\n' "$kind" "$url" "$([ "$kind" = review ] && echo 3 || echo 1)" "${repo:0:28}" "$title"
    done < <(pulls)
}

on_choose() {
    open_url "${1#* }"
}

on_item() {
    [ "$1" = r ] && recheck $(($(setting every) * 60)) list_pulls
}

list_menu
