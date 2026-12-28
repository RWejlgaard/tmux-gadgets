FOOTER="e write   x done   q close"

draw() {
    local note=""
    { IFS= read -r note < "$(state_file)"; } 2>/dev/null
    printf '\n  %s%s%s\n\n  %s\n' "$BOLD" "$NAME" "$RESET" "${note:-There is no note.}"
}

on_key() {
    case "$1" in
        e|Enter) ask "Note:" && printf '%s\n' "${ANSWER//[[:cntrl:]]/}" | save_state ;;
        x) : | save_state ;;
    esac
}

ui_loop
