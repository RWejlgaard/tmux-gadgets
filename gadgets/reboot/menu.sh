LIST_ENTER=""
FOOTER="r check again   q close"
LIST_EMPTY="Every program uses the installed libraries."
LIST_CHECK=list_outdated

header() {
    printf '  Running %s' "$(uname -r)"
    needs_reboot && printf '\n  %s[31mA newer kernel is installed. Reboot to use it.%s' "$ESC" "$RESET"
}

items() {
    local count name
    while read -r count name; do
        printf '%s\t3\t%-30s %s\n' "$name" "$name" "$([ "$count" -gt 1 ] && echo "$count processes")"
    done < <(cached 300 list_outdated)
}

on_item() {
    [ "$1" = r ] && recheck 300 list_outdated
}

list_menu
