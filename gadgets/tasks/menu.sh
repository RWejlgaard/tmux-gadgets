LIST_ENTER="tick off"
FOOTER="a add   e edit the file   q close"
LIST_EMPTY="Nothing to do."

FILE=$(expand_path "$(setting file)")

items() {
    local line due text colour
    while read -r line due text; do
        case "$due" in overdue) colour=1 ;; today) colour=3 ;; *) colour=8 ;; esac
        printf '%s %s\t%s\t%s\n' "$line" "$text" "$colour" "$text"
    done < <(list_tasks)
}

on_choose() {
    local line=${1%% *} text=${1#* } now new
    now=$(sed -n "${line}p" "$FILE")
    # The file may have changed since it was listed
    case "$now" in
        *"$text") ;;
        *) NOTICE="The file has changed, try again."; return ;;
    esac
    if [[ "$now" =~ ^[[:space:]]*[-*+]\ \[\ \]\  ]]; then
        new=${now/\[ \]/[x]}
    elif [[ "$now" =~ ^[[:space:]]*[-*+]\  ]]; then
        new="${now%%[-*+]*}- [x] $text"
    else
        new="x $now"
    fi
    # Through a variable of the environment, because -v changes backslashes. It writes in
    # the same file, which may be a link.
    NEW=$new awk -v line="$line" 'NR == line { print ENVIRON["NEW"]; next } { print }' "$FILE" > "$TMP/tasks" &&
        cat "$TMP/tasks" > "$FILE" && NOTICE="Done: $text"
}

on_item() {
    case "$1" in
        a)
            ask "New task:" || return
            # Like the tasks that are there
            if grep -q '^[[:space:]]*[-*+] \[' "$FILE" 2>/dev/null; then ANSWER="- [ ] $ANSWER"; fi
            # The last line may have no end
            [ -s "$FILE" ] && [ -n "$(tail -c 1 "$FILE")" ] && echo >> "$FILE"
            printf '%s\n' "$ANSWER" >> "$FILE" || NOTICE="Can't write to $FILE"
            ;;
        e) edit_file "$FILE" ;;
    esac
}

list_menu
