page() {
    local name text number intro
    printf '%s  You are listening to %s, on %s.\n\n' "$(coloured 1 '((o))')" "$(show_name)" "$(uname -n | cut -d . -f 1)"
    while read -r name _ text; do
        case "$name" in
            cpu) intro="Traffic on the processor" ;;
            mem|swap) intro="In real estate, memory" ;;
            temp|fans) intro="Now the weather" ;;
            disk|disk-io) intro="Storage news" ;;
            clock|worldclock|fuzzy|beats) intro="The time" ;;
            git|github|unpushed|tests) intro="From the world of culture" ;;
            net|ping|wlan|dns|tailscale) intro="Our travel desk reports" ;;
            battery|ups|watts) intro="Energy prices" ;;
            updates|reboot|services) intro="A message from the authorities" ;;
            radio|folder:*) continue ;;
            *) intro="In other news" ;;
        esac
        text=${text//[[:cntrl:]]/}
        printf '%s: %s\n' "$intro" "${text:0:36}"
    done 2>/dev/null < "$STATE_DIR/visible" | head -n $((ROWS - 9))
    number=$(number_for "$(date +%Y-%m-%d-%H)")
    printf '\n%s%s%s\n' "$DIM" "$(pick "$number" 'And now, forty minutes of fan noise.' 'Next: listeners call in with their stack traces.' 'This hour is brought to you by cron.' 'Stay tuned for white noise from /dev/urandom.')" "$RESET"
}

show_page
