LIST_ENTER=""
LIST_EMPTY="Fill in your departures in the settings, like 07:42 17:12."

items() {
    local left time
    while read -r left time; do
        if [ "$left" -lt 0 ]; then printf '%s\t8\t%s   gone\n' "$time" "$time"
        else printf '%s\t2\t%s   in %s\n' "$time" "$time" "$(long_duration $((left * 60)))"; fi
    done < <(list_departures)
}

list_menu
