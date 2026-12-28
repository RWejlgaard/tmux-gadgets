. "$ROOT/lib/fun.sh"

NAME="On this day"
CATEGORY="Fun"
ABOUT="A commit that you made on this day in an earlier year."
MENU="All of them"
MENU_SIZE=76x16
NEEDS="git"
SETTINGS=(
    "folders|Folders to look in|text|~"
    "depth|How many folders deep|number|3"
    "length|Longest text|number|30"
)

# Prints "<year> <message>" for each one, the oldest first
find_commits() {
    my_commits --date=short --format='%cd %s' | awk -v day="$(date +%m-%d)" -v year="$(date +%Y)" '
        substr($1, 6) == day && substr($1, 1, 4) < year { $1 = substr($1, 1, 4); print }' | sort -u
}

commits() {
    cached 21600 find_commits "$(date +%m-%d)" "$(setting folders)" "$(setting depth)"
}

gadget_status() {
    local list year text count
    has git || return
    list=$(commits)
    [ -n "$list" ] || return
    count=$(printf '%s\n' "$list" | grep -c .)
    # Another one every hour
    read -r year text < <(printf '%s\n' "$list" | sed -n "$(($(date +%s) / 3600 % count + 1))p")
    [ "${#text}" -gt "$(setting length)" ] && text="${text:0:$(($(setting length) - 1))}…"
    plain "$year: \"$text\""
}
