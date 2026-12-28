. "$ROOT/lib/system.sh"

NAME="Bins"
LABEL="BINS:"
CATEGORY="Other"
ABOUT="Which bin has to go out, from the evening before."
MENU="When each one is collected"
MENU_SIZE=60x14
SETTINGS=(
    "schedule|Any date and every how many days, like glass=2027-01-05/14|text|"
    "from|Show from, the day before|text|17:00"
    "until|Until, on the day|text|09:00"
)

# Prints "<days from now> <day number> <name>" for the next times of each bin
list_bins() {
    local name value first every today day
    today=$(day_number "$(date +%Y-%m-%d)")
    while IFS=$'\t' read -r name value; do
        every=${value##*/}
        first=$(day_number "${value%%/*}") && [[ "$every" =~ ^[1-9][0-9]*$ ]] || continue
        day=$((((first - today) % every + every) % every))
        echo "$day $((today + day)) $name"
        # Today's may be over, so the one after it counts too
        [ "$day" -eq 0 ] && echo "$every $((today + every)) $name"
    done < <(named_words "$(setting schedule)") | sort -n
}

gadget_status() {
    local days name now from until tonight="" today=""
    now=$(clock_minutes "$(date +%H:%M)")
    from=$(clock_minutes "$(setting from)") && until=$(clock_minutes "$(setting until)") || return
    while read -r days _ name; do
        [ "$days" -eq 0 ] && [ "$now" -lt "$until" ] && today+="${today:+, }$name"
        [ "$days" -eq 1 ] && [ "$now" -ge "$from" ] && tonight+="${tonight:+, }$name"
    done < <(list_bins)
    if [ -n "$today" ]; then paint red "$(plain "$today") today"
    elif [ -n "$tonight" ]; then paint yellow "$(plain "$tonight") tonight"; fi
}
