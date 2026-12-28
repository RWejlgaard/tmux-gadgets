FOOTER="space spin   q close"
result=""
spins=0 wins=0 a=0 b=1 c=2
{ read -r spins wins a b c < "$(state_file)"; } 2>/dev/null

machine() {
    printf '  ┌─────┬─────┬─────┐\n  │     │     │     │  o\n  │  %s  │  %s  │  %s  │ /\n  │     │     │     │/\n  └─────┴─────┴─────┘\n' \
        "${SYMBOLS[$a]}" "${SYMBOLS[$b]}" "${SYMBOLS[$c]}"
}

page() {
    machine
    printf '\n%s\n\n%sSpins: %s, jackpots: %s, paid out: 0%s\n' "$result" "$DIM" "$spins" "$wins" "$RESET"
}

on_key() {
    local i
    case "$1" in Space|Enter) ;; *) return ;; esac
    # The reels stop one after the other
    for ((i = 0; i < 18; i++)); do
        [ "$i" -lt 8 ] && a=$((RANDOM % ${#SYMBOLS[@]}))
        [ "$i" -lt 13 ] && b=$((RANDOM % ${#SYMBOLS[@]}))
        c=$((RANDOM % ${#SYMBOLS[@]}))
        printf '%s[4;1H%s' "$ESC" "$(machine | sed 's/^/  /')"
        sleep 0.08
    done
    spins=$((spins + 1))
    if [ "$a" -eq "$b" ] && [ "$b" -eq "$c" ]; then
        wins=$((wins + 1)) result=$(coloured 2 "JACKPOT! You win nothing.")
    elif [ "$a" -eq "$b" ] || [ "$b" -eq "$c" ] || [ "$a" -eq "$c" ]; then result="So close. That's how they get you."
    else result="Nothing. Which is also the jackpot."; fi
    echo "$spins $wins $a $b $c" | save_state
}

show_page
