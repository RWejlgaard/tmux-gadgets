. "$ROOT/lib/fun.sh"

NAME="Year"
CATEGORY="Time"
ABOUT="How much of the year is gone."
MENU="The months and days that are left"
MENU_SIZE=46x20

# Prints "<year> <day of the year> <days in the year>"
year_days() {
    local year first
    year=$(date +%Y)
    first=$(day_number "$year-01-01")
    echo "$year $(($(day_number "$(date +%Y-%m-%d)") - first + 1)) $(($(day_number "$((year + 1))-01-01") - first))"
}

# bar <done> <total> <width>
bar() {
    local i out=""
    for ((i = 0; i < $3; i++)); do [ $(((i + 1) * $2)) -le $(($1 * $3)) ] && out+="▓" || out+="░"; done
    echo "$out"
}

gadget_status() {
    local year day days
    read -r year day days < <(year_days)
    # The day itself isn't over yet
    echo "$year $(bar $((day - 1)) "$days" 10) $(((day - 1) * 100 / days))%"
}
