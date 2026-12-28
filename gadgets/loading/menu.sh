page() {
    local now i
    now=$(($(date +%s) / 3))
    for ((i = 4; i >= 1; i--)); do
        printf '%s %s\n' "$(coloured 2 ✓)" "$(pick $((now - i)) "${STEPS[@]}")"
    done
    printf '%s %s...\n\n' "$(pick "$SECONDS" - '\' '|' /)" "$(pick "$now" "${STEPS[@]}")"
    printf '▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░ 99%%\n%sAbout a minute left%s\n' "$DIM" "$RESET"
}

REFRESH=1
show_page
