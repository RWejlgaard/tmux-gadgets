. "$ROOT/lib/system.sh"

NAME="Colleagues"
CATEGORY="Time"
ABOUT="What time it is for people elsewhere: green while they work, and grey while they're probably asleep."
MENU="Everyone, and what they're probably doing"
MENU_SIZE=60x18
SETTINGS=(
    "people|People or places|text|NYC=America/New_York TYO=Asia/Tokyo"
    "work|They work from|text|09:00"
    "home|until|text|17:00"
    "awake|They're awake from|text|07:30"
    "asleep|until|text|22:30"
)

# Prints "<work|free|asleep> <tab> <name> <tab> <day and time>"
list_people() {
    local name zone minute time state
    while IFS=$'\t' read -r name zone; do
        [[ "$zone" =~ ^[A-Za-z0-9_+-]+(/[A-Za-z0-9_+-]+)*$ ]] || continue
        # Without its file, date would say that it's the time in London
        [ -f "/usr/share/zoneinfo/$zone" ] || [ -f "/etc/zoneinfo/$zone" ] || continue
        time=$(TZ=$zone LC_ALL=C date '+%a %H:%M')
        minute=$(clock_minutes "${time#* }")
        if between "$minute" work home && [[ "$time" != S* ]]; then state=work
        elif between "$minute" awake asleep; then state=free
        else state=asleep; fi
        printf '%s\t%s\t%s\n' "$state" "$name" "$time"
    done < <(named_words "$(setting people)")
}

# between <minute> <setting> <setting>
between() {
    local from to
    from=$(clock_minutes "$(setting "$2")") && to=$(clock_minutes "$(setting "$3")") || return 1
    [ $((($1 - from + 1440) % 1440)) -lt $(((to - from + 1440) % 1440)) ]
}

gadget_status() {
    local state name time out="" colour
    while IFS=$'\t' read -r state name time; do
        case "$state" in work) colour=green ;; free) colour=default ;; *) colour=colour8 ;; esac
        out+="${out:+  }$(paint "$colour" "$(plain "$name") ${time#* }")"
    done < <(list_people)
    [ -n "$out" ] && printf '%s\n' "$out"
}
