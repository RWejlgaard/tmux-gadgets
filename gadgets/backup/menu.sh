FOOTER="r check again   q close"

draw() {
    local time from
    read -r time from < <(cached 1800 last_backup "$(setting file)")
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if checking last_backup; then
        printf '  Checking...\n'
    elif [ -z "$time" ]; then
        printf '  Nothing here knows about your backups. Choose a file that\n  changes with every backup in the settings of this gadget.\n'
    elif [ "$time" = - ]; then
        printf '  There is no backup according to %s.\n' "${from//[[:cntrl:]]/}"
    else
        printf '  The last one was %s%s ago%s.\n\n  %sAccording to%s %s\n' "$BOLD" "$(duration $(($(date +%s) - time)))" "$RESET" "$DIM" "$RESET" "${from//[[:cntrl:]]/}"
    fi
}

on_key() {
    [ "$1" = r ] && recheck 1800 last_backup "$(setting file)"
}

ui_loop
