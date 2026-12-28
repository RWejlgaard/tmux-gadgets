LIST_ENTER=""
LIST_EMPTY="Fill in people in the settings, like Kim=Asia/Seoul."

items() {
    local state name time colour text
    while IFS=$'\t' read -r state name time; do
        case "$state" in work) colour=2 text="probably at work" ;; free) colour="" text="probably awake" ;; *) colour=8 text="probably asleep" ;; esac
        printf '%s\t%s\t%-20s %s   %s\n' "$name" "$colour" "$name" "$time" "$text"
    done < <(list_people)
}

list_menu
