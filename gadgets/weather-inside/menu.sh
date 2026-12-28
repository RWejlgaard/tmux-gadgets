page() {
    local sky text now
    IFS=$'\t' read -r sky text < <(weather)
    case "$sky" in
        sun) coloured 220 '   \   |   /  '; echo; coloured 220 '  --  ( )  --  '; echo; coloured 220 '   /   |   \  '; echo ;;
        cloud) coloured 250 '      .--.    '; echo; coloured 250 '   .-(    ).  '; echo; coloured 250 '  (___.__)__) '; echo ;;
        rain) coloured 250 '     .-(  ).   '; echo; coloured 250 '    (___(__)   '; echo; coloured 39 "    ' ' ' ' '  "; echo ;;
        *) coloured 245 '  ~~~~ ~~~~~ ~~'; echo; coloured 245 ' ~~~~~~ ~~~ ~~~'; echo; coloured 226 '    _/   _/    '; echo ;;
    esac
    now=$(number_for "$(date +%Y-%m-%d)")
    printf '\n%s%s%s\n\n' "$BOLD" "$text" "$RESET"
    printf '%sTonight%s   %s\n' "$DIM" "$RESET" "$(pick "$now" 'Clear, with a chance of updates' 'Patches of cron' 'Light swapping in the north' 'Calm, until the backup starts')"
    printf '%sTomorrow%s  %s\n' "$DIM" "$RESET" "$(pick $((now / 7)) 'Builds moving in from the west' 'Mostly idle' 'Scattered browser tabs' 'Warm near the graphics card' 'Fog around the config files')"
}

show_page
