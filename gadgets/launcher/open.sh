# A tmux menu of the commands

items=()
count=0
while IFS=$'\t' read -r line name where _; do
    count=$((count + 1))
    key=""
    [ "$count" -le 9 ] && key=$count
    # Only the number of the line goes into the command of the menu, because anything
    # can be in the others
    if [ "$where" = popup ]; then
        action=$(open_script start 100x30 "$line")
    else
        action=$(run_script start "$line" "$CLIENT")
    fi
    items+=(" $(plain "$name")" "$key" "$action")
done < <(list_commands)
[ "$count" -eq 0 ] && items+=("-No commands yet" "" "")
items+=("" " Edit this list" e "$(run_script edit "$CLIENT")")
show_menu "Run" "${items[@]}"
