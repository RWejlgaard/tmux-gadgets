FOOTER="r check again   q close"

draw() {
    local time mm now text bar
    now=$(date +%s)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    [ -n "$(setting place)" ] || { printf '  Fill in your place in the settings of this gadget.\n'; return; }
    [ -n "$(rain)" ] || { printf '  Checking...\n'; return; }
    while read -r time mm; do
        [ $((time + 900)) -gt "$now" ] || continue
        [ "$time" -le "$now" ] && text="now" || text="in $(long_duration $((time - now)))"
        bar=$(awk -v mm="$mm" 'BEGIN { n = mm * 6; if (n > 28) n = 28; for (i = 0; i < n; i++) printf "█" }')
        printf '  %-10s %s[34m%s%s %s\n' "$text" "$ESC" "$bar" "$RESET" "$([ "$mm" = 0 ] && echo dry || echo "$mm mm/h")"
    done < <(rain)
}

on_key() {
    [ "$1" = r ] && [ -n "$(setting place)" ] && recheck 600 fetch_rain "$(setting place)"
}

ui_loop
