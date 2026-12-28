. "$ROOT/lib/fun.sh"

NAME="Plant"
LABEL="PLANT:"
CATEGORY="Fun"
ABOUT="It grows with every day in a row that you commit something, and wilts when you don't."
MENU="The last weeks"
MENU_SIZE=54x20
NEEDS="git"
SETTINGS=(
    "folders|Folders to look in|text|~"
    "depth|How many folders deep|number|3"
    "weekend|Weekends count|on,off|off"
)

# Prints the dates you committed on, the last one first
list_days() {
    my_commits --since="1 year ago" --format=%cd --date=short | sort -ru
}

# Prints "<days in a row> <days since the last one>"
growth() {
    cached 900 list_days "$(setting folders)" "$(setting depth)" | {
        local today day date row=0 since="" last=""
        today=$(day_number "$(date +%Y-%m-%d)")
        while read -r date; do
            day=$(day_number "$date") || continue
            if [ -z "$last" ]; then since=$(days_off "$day" "$today")
            elif [ "$(days_off "$day" "$last")" -gt 1 ]; then break; fi
            row=$((row + 1)) last=$day
        done
        [ -n "$since" ] && echo "$row $since"
    }
}

# days_off <day> <later day>: how many days that is, maybe without weekends
days_off() {
    local i count=0
    if [ "$(setting weekend)" = on ] || [ $(($2 - $1)) -gt 30 ]; then
        echo $(($2 - $1))
        return
    fi
    for ((i = $1 + 1; i <= $2; i++)); do
        # 1 January 1970 was a Thursday
        [ $(((i + 3) % 7)) -lt 5 ] && count=$((count + 1))
    done
    echo "$count"
}

gadget_status() {
    local row="" since=""
    has git || return
    read -r row since < <(growth)
    [ -n "$row" ] || return
    if [ "$since" -gt 7 ]; then paint red "_ gone"
    elif [ "$since" -gt 2 ]; then paint yellow "\\,, thirsty for $since days"
    elif [ "$row" -ge 30 ]; then paint green "\\❀/ day $row"
    elif [ "$row" -ge 7 ]; then paint green "\\|/ day $row"
    elif [ "$row" -ge 3 ]; then paint green "\\| day $row"
    else paint green ". day $row"; fi
}
