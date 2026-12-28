LIST_ENTER=""
FOOTER="r check again   q close"
LIST_EMPTY="Nothing today or tomorrow."
LIST_CHECK=list_events

items() {
    local start when title before="" now colour
    now=$(date +%s)
    while IFS=$'\t' read -r start when title; do
        [ "${when%% *}" = "$before" ] || printf '\t\t%s\n' "${when%% *}"
        before=${when%% *}
        colour=8
        [ "$start" != - ] && [ "$start" -gt "$now" ] && colour=2
        when=${when#* }
        printf '%s\t%s\t%-8s %s\n' "$before $when $title" "$colour" "${when:-all day}" "$title"
    done < <(events)
}

on_item() {
    [ "$1" = r ] && recheck 300 list_events
}

list_menu
