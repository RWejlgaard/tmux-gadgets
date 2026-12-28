FOOTER="r check again   q close"

page() {
    local row="" since="" today day week i days height
    read -r row since < <(growth)
    if [ -z "$row" ]; then
        checking list_days && echo "Checking..." || echo "Nothing planted yet. Commit something."
        return
    fi
    if [ "$since" -gt 7 ]; then printf '      ___\n     (x_x)\n'
    else
        height=$((row / 5 + 1))
        [ "$height" -gt 4 ] && height=4
        if [ "$row" -ge 30 ]; then coloured 213 '     ❀ ❀ ❀'; echo; elif [ "$since" -gt 2 ]; then coloured 3 '     ,_ _,'; echo; fi
        for ((i = 0; i < height; i++)); do coloured 2 '      \|/'; echo; done
    fi
    printf '    [_____]\n     \\___/\n\n%s days in a row, the last one %s\n\n' "$row" "$([ "$since" -eq 0 ] && echo today || echo "$since days ago")"
    days=" $(cached 900 list_days "$(setting folders)" "$(setting depth)" | head -n 60 | tr '\n' ' ')"
    today=$(day_number "$(date +%Y-%m-%d)")
    # A row for each week, from Monday
    for week in 3 2 1 0; do
        for ((i = 0; i < 7; i++)); do
            day=$((today - (today + 3) % 7 - week * 7 + i))
            if [ "$day" -gt "$today" ]; then printf '  '
            elif [[ "$days" = *" $(date_of "$day") "* ]]; then coloured 2 '■ '
            else coloured 8 '· '; fi
        done
        echo
    done
}

# date_of <day number>: as yyyy-mm-dd
date_of() {
    if [ "$OS" = Darwin ]; then TZ=UTC date -r $(($1 * 86400)) +%Y-%m-%d; else TZ=UTC date -d "@$(($1 * 86400))" +%Y-%m-%d; fi
}

on_key() {
    [ "$1" = r ] && recheck 900 list_days "$(setting folders)" "$(setting depth)"
}

show_page
