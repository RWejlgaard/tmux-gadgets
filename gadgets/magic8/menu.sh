FOOTER="space shake it   q close"

page() {
    local answer=""
    { IFS= read -r answer < "$(state_file)"; } 2>/dev/null
    printf '%s\n' '        _.-----._' '      .´  _____  `.' '     /   /     \   \' '    |   |   8   |   |' '     \   \_____/   /' '      `._       _.´' '         `-----´'
    printf '\n%*s%s%s%s\n' $(((26 - ${#answer}) / 2)) "" "$BOLD" "${answer:-Think of a question.}" "$RESET"
}

on_key() {
    local i
    case "$1" in Space|Enter) ;; *) return ;; esac
    for i in 1 2 3 4; do
        printf '%s[4;1H%s' "$ESC" "$(page | head -n 7 | sed "s/^/$([ $((i % 2)) -eq 0 ] && echo ' ' || echo '   ')/")"
        sleep 0.12
    done
    pick "$RANDOM" "${ANSWERS[@]}" | save_state
}

show_page
