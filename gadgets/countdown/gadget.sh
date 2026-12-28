. "$ROOT/lib/system.sh"

NAME="Countdown"
CATEGORY="Time"
ABOUT="The days until something you're waiting for."
MENU="All of them"
MENU_SIZE=62x14
SETTINGS=(
    "dates|Dates, like holiday=2027-02-07|text|"
    "within|Show within (days)|number|365"
)

# Prints "<days> <day number> <name>", the first one first
list_dates() {
    local name date day today
    today=$(day_number "$(date +%Y-%m-%d)")
    while IFS=$'\t' read -r name date; do
        day=$(day_number "$date") && [ "$day" -ge "$today" ] && echo "$((day - today)) $day $name"
    done < <(named_words "$(setting dates)") | sort -n
}

gadget_status() {
    local days="" name=""
    read -r days _ name < <(list_dates)
    [ -n "$days" ] && [ "$days" -le "$(setting within)" ] || return
    name=$(plain "$(printf '%s' "$name" | tr '[:lower:]' '[:upper:]')")
    case "$days" in
        0) paint green "$name: today!" ;;
        1) paint green "$name: tomorrow" ;;
        *) echo "$name: $days days" ;;
    esac
}
