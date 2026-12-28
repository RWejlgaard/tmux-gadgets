FOOTER="space I blinked   q close"
started=$SECONDS best=0 says="Don't blink."
{ read -r best < "$(state_file)"; } 2>/dev/null

page() {
    printf '%s\n' '    .-----------.' '   /             \' '  |   (O)   (O)   |' '  |       _       |' '   \             /' "    \`-----------´"
    printf '\n%s   %s%s\n%sYour best is %s seconds.%s\n' "$BOLD$((SECONDS - started))$RESET" "$says" "" "$DIM" "$best" "$RESET"
}

on_key() {
    [ "$1" = Space ] || return
    if [ $((SECONDS - started)) -gt "$best" ]; then
        best=$((SECONDS - started))
        echo "$best" | save_state
    fi
    says=$(pick "$RANDOM" "I saw that." "I win. Again?" "I have no eyelids, you know.")
    started=$SECONDS
}

REFRESH=1
show_page
