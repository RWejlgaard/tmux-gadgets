page() {
    local day
    day=$(today_number)
    printf '%s was born under the sign of %s%s%s.\n\n' "$(uname -n | cut -d . -f 1)" "$BOLD" "$(pick "$(number_for "$(uname -n)")" "${SIGNS[@]}")" "$RESET"
    printf '%s.\n\n' "$(pick "$day" "${READINGS[@]}")"
    printf '%sLove%s     %s\n' "$DIM" "$RESET" "$(pick $((day / 3)) 'Someone new will connect on port 22.' 'An old process refuses to let go.' 'You two are out of sync. Try rsync.' 'Do not ignore SIGCHLD tonight.')"
    printf '%sWork%s     %s\n' "$DIM" "$RESET" "$(pick $((day / 5)) 'It works on your machine. Leave it there.' 'Today is a good day to read the logs.' 'A colleague brings a merge conflict.' 'Do not trust green tests before noon.')"
    printf '%sHealth%s   %s\n' "$DIM" "$RESET" "$(pick $((day / 7)) 'Get up and garbage collect.' 'Your fans believe in you.' 'Drink water. Keep it off the keyboard.' 'Sleep for more than 1 second.')"
    printf '\n%sLucky port %s, lucky signal %s%s\n' "$DIM" $((day % 64511 + 1024)) $((day % 31 + 1)) "$RESET"
}

show_page
