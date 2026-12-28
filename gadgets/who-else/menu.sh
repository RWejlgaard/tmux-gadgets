LIST_ENTER=""
LIST_EMPTY="It's just you."

items() {
    local name where since
    while read -r name where since; do
        printf '%s %s\t3\t%-14s %-26s %s\n' "$name" "$where" "$name" "${where:0:26}" "$since"
    done < <(list_others)
}

list_menu
