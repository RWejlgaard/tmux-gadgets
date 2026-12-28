FOOTER="space flip   q close"
side="" heads=0 tails=0
{ read -r side heads tails < "$(state_file)"; } 2>/dev/null

page() {
    printf '%s\n' "$(coloured 220 '      _______')" "$(coloured 220 '    /         \')" "$(coloured 220 "$(printf '   |  %-7s  |' "$(printf '%s' "${side:-flip me}" | tr '[:lower:]' '[:upper:]')")")" "$(coloured 220 '    \_______/')"
    echo
    case "$side" in
        heads) printf 'So it is %s%s%s.\n' "$BOLD" "$(setting heads)" "$RESET" ;;
        tails) printf 'So it is %s%s%s.\n' "$BOLD" "$(setting tails)" "$RESET" ;;
        *) echo ;;
    esac
    printf '\n%sSo far %s: %s, %s: %s%s\n' "$DIM" "$(setting heads)" "$heads" "$(setting tails)" "$tails" "$RESET"
}

on_key() {
    local shape
    case "$1" in Space|Enter) ;; *) return ;; esac
    for shape in '(     )' ' (   ) ' '  ( )  ' '   |   ' '  ( )  ' ' (   ) '; do
        printf '%s[4;1H%s[J\n\n         %s' "$ESC" "$ESC" "$(coloured 220 "$shape")"
        sleep 0.09
    done
    if [ $((RANDOM % 2)) -eq 0 ]; then side=heads heads=$((heads + 1)); else side=tails tails=$((tails + 1)); fi
    echo "$side $heads $tails" | save_state
}

show_page
