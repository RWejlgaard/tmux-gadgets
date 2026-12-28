# For the gadgets that aren't too serious. Loads lib/system.sh as well:
#   . "$ROOT/lib/fun.sh"

. "$ROOT/lib/system.sh"

# number_for <text>: always the same number for the same text. With the date in it, it
# changes every day.
number_for() {
    printf '%s' "$1" | cksum | cut -d ' ' -f 1
}

# pick <number> <item...>: prints one of the items
pick() {
    local number=$1
    shift
    shift $((number % $#))
    printf '%s\n' "$1"
}

# times <number> <text>: the text that many times
times() {
    local i out=""
    for ((i = 0; i < $1; i++)); do out+=$2; done
    echo "$out"
}

# coloured <number of a colour> <text>: for in a menu
coloured() {
    printf '%s[38;5;%sm%s%s' "$ESC" "$1" "$2" "$RESET"
}

# value_of <cpu|mem|temp>: the number that gadget shows. It uses its last sample, or has it
# take one if that is old, which happens if the gadget is off.
value_of() {
    local time="" value=""
    read -r time value < <(tail -n 1 "$STATE_DIR/samples/$1" 2>/dev/null)
    if [ -z "$value" ] || [ $(($(date +%s) - time)) -gt 30 ]; then
        value=$(cached 15 "measure_$1")
    fi
    echo "${value%%.*}"
}

measure_cpu() { measure cpu; }
measure_mem() { measure mem; }
measure_temp() { measure temp; }

measure() (
    load_gadget "$1" && strip_styles "$(gadget_status)" | grep -oE '[0-9]+' | head -n 1
)

# show_page: a menu with the name of the gadget above what the function page prints
show_page() {
    ui_loop page_frame
}

page_frame() {
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    page | sed 's/^/  /'
}
