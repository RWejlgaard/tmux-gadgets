. "$ROOT/lib/system.sh"

NAME="Commute"
LABEL="TRAIN:"
CATEGORY="Time"
ABOUT="Your usual trains or buses, from a while before you have to leave. A command of yours can tell if they're on time."
MENU="The departures of today"
MENU_SIZE=60x16
SETTINGS=(
    "times|Departures, like 07:42 17:12|text|"
    "before|Show from (minutes before)|number|30"
    "warn|Yellow from (minutes before)|number|15"
    "crit|Red from (minutes before)|number|8"
    "weekend|Also in the weekend|on,off|off"
    "command|Command that prints a delay, for the time in \$1|text|"
)

ask_command() {
    with_timeout 20 bash -c "$(setting command)" commute "$1" 2>/dev/null </dev/null | head -n 1
}

# Prints "<minutes from now> <time>" for each departure
list_departures() {
    local now time minute
    now=$(clock_minutes "$(date +%H:%M)")
    words "$(setting times)" | while IFS= read -r time; do
        minute=$(clock_minutes "$time") && echo "$((minute - now)) $time"
    done | sort -n
}

gadget_status() {
    local left="" time="" text=""
    [ "$(setting weekend)" = on ] || [ "$(date +%u)" -le 5 ] || return
    read -r left time < <(list_departures | grep -v '^-')
    [ -n "$left" ] && [ "$left" -le "$(setting before)" ] || return
    [ -n "$(setting command)" ] && text=$(cached 120 ask_command "$time")
    text=$(plain "${text:-in ${left}m}")
    paint "$(level "$left")" "$time $text"
}
