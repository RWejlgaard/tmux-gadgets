draw() {
    local watts="" date joules
    { read -r _ _ _ watts < "$(state_file)"; } 2>/dev/null
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if [ -z "$watts" ]; then
        printf '  This computer does not say how much power it uses.\n'
        return
    fi
    printf '  %sNow%s   %s W\n\n' "$DIM" "$RESET" "$(awk -v w="$watts" 'BEGIN { printf "%.1f", w / 1000000 }')"
    tail -n $((ROWS - 6)) "$(state_file days)" 2>/dev/null | sort -r | while read -r date joules; do
        printf '  %-14s %8s kWh  %s%s\n' "$(day_text "$(day_number "$date")")" \
            "$(awk -v j="$joules" 'BEGIN { printf "%.3f", j / 3600000 }')" "$(setting currency)" "$(cost "$joules")"
    done
}

ui_loop
