draw() {
    local days="" rate="" history="" free=""
    read -r days rate history free < <(cached 600 predict)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if [ -z "$days" ]; then
        printf '  Checking...\n'
        return
    fi
    if [ "$days" != - ]; then
        printf '  %s%s days%s, on %s\n\n' "$BOLD" "$days" "$RESET" "$(day_text $(($(day_number "$(date +%Y-%m-%d)") + days)))"
    elif [ "${history%.*}" -lt 1 ]; then
        printf '  It needs a day of history before it can tell.\n\n'
    else
        printf '  It is not filling up.\n\n'
    fi
    printf '  %sFree%s              %s GB\n' "$DIM" "$RESET" "$free"
    [ "${history%.*}" -lt 1 ] && return
    printf '  %sGrows%s             %s GB a day\n' "$DIM" "$RESET" "$rate"
    printf '  %sLooked at%s         the last %s days\n' "$DIM" "$RESET" "$history"
}

ui_loop
