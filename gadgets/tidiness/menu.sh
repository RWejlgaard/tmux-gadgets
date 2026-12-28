LIST_ENTER=""
LIST_EMPTY="No commits today, so no mess either."
LIST_CHECK=count_changes

items() {
    local added deleted name
    while read -r added deleted name; do
        printf '%s\t%s\t%-28s +%-8s -%-8s %s\n' "$name" "$([ "$deleted" -ge "$added" ] && echo 2 || echo 3)" "${name:0:28}" "$(thousands "$added")" "$(thousands "$deleted")" "$([ "$deleted" -ge "$added" ] && echo tidy)"
    done < <(changes)
}

list_menu
