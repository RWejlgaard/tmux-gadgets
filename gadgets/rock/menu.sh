FOOTER="p pet it   q close"
says="It's there for you."

page() {
    local pets=0
    { read -r pets < "$(state_file)"; } 2>/dev/null
    coloured 245 '         _____'; echo; coloured 245 '     .--´     `-.'; echo; coloured 245 '    /            \'; echo; coloured 245 '   (______________)'; echo
    printf '\n%s\n\n%sTimes petted: %s%s\n' "$says" "$DIM" "${pets:-0}" "$RESET"
}

on_key() {
    local pets=0
    [ "$1" = p ] || [ "$1" = Space ] || return
    { read -r pets < "$(state_file)"; } 2>/dev/null
    echo $((${pets:-0} + 1)) | save_state
    says=$(pick "$RANDOM" "It didn't move. It never does." "You feel that it liked that." "Cool, and a bit rough." "It has no notes." "It would do the same for you, if it could.")
}

show_page
