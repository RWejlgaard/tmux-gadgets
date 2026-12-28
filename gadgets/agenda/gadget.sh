. "$ROOT/lib/system.sh"

NAME="Agenda"
CATEGORY="Time"
ABOUT="Your next appointment, from an hour before it starts."
MENU="Appointments of today and tomorrow"
MENU_SIZE=70x22
NEEDS="khal or gcalcli, or icalBuddy on macOS"
SETTINGS=(
    "before|Show from (minutes before)|number|60"
    "warn|Yellow from (minutes before)|number|15"
    "crit|Red from (minutes before)|number|5"
    "length|Longest title|number|24"
)

# khal prints dates the way you've set it up, so give it your own configuration with only
# those changed
khal_events() {
    local config="${XDG_CONFIG_HOME:-$HOME/.config}/khal/config" own
    own=$(mktemp) || return 1
    {
        awk '
            /^\[locale\]/ { inside = 1; next }
            /^\[[^\[]/ { inside = 0 }
            inside && /(date|time)format/ { next }
            inside { locale = locale $0 "\n"; next }
            { print }
            END { printf "[locale]\n%s", locale }' "$config" 2>/dev/null
        printf '%s\n' 'timeformat = %H:%M' 'dateformat = %Y-%m-%d' 'longdateformat = %Y-%m-%d' \
            'datetimeformat = %Y-%m-%d %H:%M' 'longdatetimeformat = %Y-%m-%d %H:%M'
    } > "$own"
    khal -c "$own" list --day-format "" --format "{start-date-long} {start-time}"$'\t'"{title}" today 2d
    rm -f "$own"
}

# Prints "<start> <tab> <when> <tab> <title>", by time. The start is in seconds since 1970,
# or - for something that takes all day.
list_events() {
    local date time title start end
    {
        if has khal; then
            khal_events || return 1
        elif has gcalcli; then
            end=$(date -d "+2 days" +%Y-%m-%d 2>/dev/null || date -v+2d +%Y-%m-%d)
            gcalcli --nocolor agenda --tsv today "$end" 2>/dev/null </dev/null | awk -F'\t' '$1 ~ /^[0-9]/ { print $1 " " $2 "\t" $NF }'
        elif has icalBuddy; then
            icalBuddy -nc -nrd -b "" -iep "datetime,title" -po "datetime,title" -ps "|"$'\t'"|" \
                -df "%Y-%m-%d" -tf "%H:%M" eventsToday+1 |
                awk -F'\t' '{ sub(/ - .*/, "", $1); sub(/ at /, " ", $1); print $1 "\t" $2 }'
        fi
    } | grep '^[0-9]' | sort -u | while IFS=$'\t' read -r date title; do
        time=${date#* } date=${date%% *}
        [[ "$time" =~ ^[0-9]{1,2}:[0-9]{2}$ ]] || time=""
        start=-
        [ -n "$time" ] && start=$(epoch "$date" "$time")
        printf '%s\t%s\t%s\n' "${start:--}" "$date $time" "$title"
    done
}

events() {
    cached 300 list_events
}

gadget_status() {
    local start title minutes="" now length
    now=$(date +%s)
    while IFS=$'\t' read -r start _ title; do
        [ "$start" != - ] || continue
        # For a moment after the start too
        minutes=$(((start - now) / 60))
        [ $((start - now)) -gt -180 ] && break
        minutes=""
    done < <(events)
    [ -n "$minutes" ] && [ "$minutes" -le "$(setting before)" ] || return
    length=$(setting length)
    [ "${#title}" -gt "$length" ] && title="${title:0:$((length - 1))}…"
    title=$(plain "$title")
    if [ "$minutes" -le 0 ]; then paint red "$title now"
    elif [ "$minutes" -gt "$(setting warn)" ]; then echo "$title in ${minutes}m"
    else paint "$(level "$minutes")" "$title in ${minutes}m"
    fi
}
