page() {
    local name now tenths low high
    printf '%s%-8s %6s   %-10s %6s %6s   %s%s\n' "$DIM" "" "Now" "Change" "Low" "High" "Advice" "$RESET"
    while read -r name now tenths low high; do
        printf '%-8s %6s   ' "$name" "$now"
        if [ "$tenths" -gt 0 ]; then coloured 2 "$(change "$tenths")"; elif [ "$tenths" -lt 0 ]; then coloured 1 "$(change "$tenths")"; else change 0 | tr -d '\n'; fi
        printf '%*s %6s %6s   %s\n' $((9 - ${#tenths} < 1 ? 1 : 5)) "" "${low%.*}" "${high%.*}" "$([ "$tenths" -gt 0 ] && echo Buy || { [ "$tenths" -lt 0 ] && echo Sell || echo Hold; })"
    done < <(quotes)
    printf '\n%s%s%s\n' "$DIM" "$(pick "$(number_for "$(date +%Y-%m-%d-%H)")" \
        'Analysts expect a rally as soon as you open a browser.' 'Memory futures are up on news of another Electron app.' \
        'Traders are nervous about the next build.' 'The market has priced in your lunch break.')" "$RESET"
    printf '%sThis is not financial advice.%s\n' "$DIM" "$RESET"
}

show_page
