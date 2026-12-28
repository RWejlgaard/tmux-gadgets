# Runs a command: <number of its line> [client]

IFS=$'\t' read -r _ name where command < <(list_commands | awk -F'\t' -v line="$1" '$1 == line')
[ -n "$command" ] || exit
case "$where" in
    popup)
        "${SHELL:-bash}" -c "$command"
        printf '\n  Press any key to close.'
        IFS= read -rsn1 _
        ;;
    background)
        if output=$("${SHELL:-bash}" -c "$command" 2>&1 </dev/null); then
            notify "$name is done"
        else
            notify "$name failed: $(printf '%s\n' "$output" | tail -n 1)"
        fi
        ;;
    *) tmux new-window -t "$(tmux display-message -c "$2" -p '#{session_id}'):" -n "$(plain "$name")" "$command" ;;
esac
