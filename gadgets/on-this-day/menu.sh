LIST_ENTER=""
LIST_EMPTY="Nothing. Make a commit today, for next year."
LIST_CHECK=find_commits

items() {
    local year text i=0
    while read -r year text; do
        i=$((i + 1))
        printf '%s\t3\t%s   %s\n' "$i" "$year" "$text"
    done < <(commits)
}

list_menu
