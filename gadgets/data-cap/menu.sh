draw() {
    local period="" used=0 counter=- limit left days
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if [ -z "$(setting networks)" ]; then
        printf '  Fill in the names of your networks with a limit in the settings.\n  You are on: %s\n' "$(current_networks | tr '\n' ' ')"
        return
    fi
    { read -r period used counter < "$(state_file)"; } 2>/dev/null
    [ -n "$period" ] || return
    limit=$(setting limit)
    left=$((limit * 1000 - used / 1000000))
    [ "$left" -lt 0 ] && left=0
    # A month further is near enough
    days=$(($(day_number "$period") + 30 - $(day_number "$(date +%Y-%m-%d)")))
    [ "$days" -lt 1 ] && days=1
    printf '  %sUsed%s         %s.%s of %s GB, since %s\n' "$DIM" "$RESET" $((used / 1000000000)) $((used / 100000000 % 10)) "$limit" "$period"
    printf '  %sLeft%s         %s MB\n' "$DIM" "$RESET" "$(thousands "$left")"
    printf '  %sA day%s        %s MB, for about %s days\n\n' "$DIM" "$RESET" "$(thousands $((left / days)))" "$days"
    [ "$counter" = - ] && printf '  You are on another network now, so it is not counting.\n' || printf '  It is counting now.\n'
}

ui_loop
