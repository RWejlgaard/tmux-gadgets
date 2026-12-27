# Month shown, relative to the current one
month_offset=0

MONTHS=(January February March April May June July August September October November December)

is_leap() {
    [ $(($1 % 4)) -eq 0 ] && { [ $(($1 % 100)) -ne 0 ] || [ $(($1 % 400)) -eq 0 ]; }
}

days_in_month() {
    case "$2" in
        4|6|9|11) echo 30 ;;
        2) is_leap "$1" && echo 29 || echo 28 ;;
        *) echo 31 ;;
    esac
}

# month_weeks <year> <month>: one line per week, "<ISO week> <day of its Monday>".
# That day is zero or less if the week starts in the month before.
month_weeks() {
    local y=$1 m=$2 days before=0 i first monday thursday week year_days previous_days
    days=$(days_in_month "$y" "$m")
    for ((i = 1; i < m; i++)); do
        before=$((before + $(days_in_month "$y" "$i")))
    done
    is_leap "$y" && year_days=366 || year_days=365
    is_leap $((y - 1)) && previous_days=366 || previous_days=365
    # Weekday of the first of the month, 0 for Monday. 1 January of year 1 was a
    # Monday.
    first=$((((y - 1) * 365 + (y - 1) / 4 - (y - 1) / 100 + (y - 1) / 400 + before) % 7))
    for ((monday = 1 - first; monday <= days; monday += 7)); do
        # A week belongs to the year that its Thursday is in
        thursday=$((before + monday + 3))
        if [ "$thursday" -lt 1 ]; then
            thursday=$((thursday + previous_days))
        elif [ "$thursday" -gt "$year_days" ]; then
            thursday=$((thursday - year_days))
        fi
        week=$(((thursday - 1) / 7 + 1))
        echo "$week $monday"
    done
}

draw() {
    local today_y today_m today_d months y m days title week monday i day
    read -r today_y today_m today_d <<< "$(date '+%Y %m %d')"
    # Without 10#, 08 and 09 would be invalid octal numbers
    today_m=$((10#$today_m)) today_d=$((10#$today_d))
    months=$((today_y * 12 + today_m - 1 + month_offset))
    y=$((months / 12)) m=$((months % 12 + 1))
    days=$(days_in_month "$y" "$m")

    printf '\n  %s%-28s%s%8s\n\n' "$BOLD" "$(LC_ALL=C date '+%A') $today_d ${MONTHS[$((today_m - 1))]}" "$RESET" "$(date +%H:%M:%S)"
    title="${MONTHS[$((m - 1))]} $y"
    i=$(((32 - ${#title}) / 2))
    printf '  ‹ %*s%s%s%s%*s ›\n\n' "$i" "" "$BOLD" "$title" "$RESET" $((32 - i - ${#title})) ""
    printf '    %sWk    Mo  Tu  We  Th  Fr  Sa  Su%s\n' "$DIM" "$RESET"
    while read -r week monday; do
        printf '    %s%2d%s   ' "$DIM" "$week" "$RESET"
        for ((i = 0; i < 7; i++)); do
            day=$((monday + i))
            if [ "$day" -lt 1 ] || [ "$day" -gt "$days" ]; then
                printf '    '
            elif [ "$month_offset" -eq 0 ] && [ "$day" -eq "$today_d" ]; then
                printf '%s %2d %s' "$REV" "$day" "$RESET"
            elif [ "$i" -ge 5 ]; then
                printf '%s[38;5;4m %2d %s' "$ESC" "$day" "$RESET"
            else
                printf ' %2d ' "$day"
            fi
        done
        printf '\n'
    done < <(month_weeks "$y" "$m")
}

on_key() {
    case "$1" in
        Left|h) month_offset=$((month_offset - 1)) ;;
        Right|l) month_offset=$((month_offset + 1)) ;;
        Up|k) month_offset=$((month_offset - 12)) ;;
        Down|j) month_offset=$((month_offset + 12)) ;;
        t) month_offset=0 ;;
    esac
}

# The arrows on either side of the month, with some room around them
on_click() {
    [ "$2" -eq 4 ] || return
    if [ "$1" -le 6 ]; then on_key Left; elif [ "$1" -ge 35 ]; then on_key Right; fi
}

REFRESH=1
FOOTER="←→ month  ↑↓ year  t today  q close"
ui_loop
