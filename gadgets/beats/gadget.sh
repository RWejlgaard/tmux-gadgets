. "$ROOT/lib/fun.sh"

NAME="Internet Time"
CATEGORY="Time"
ABOUT="The time in beats. There are 1000 in a day, and they're the same everywhere."
MENU="What the beats are in hours"
MENU_SIZE=46x17

# to_beats <seconds since 1970>. The day starts at midnight in Biel, without summer time.
to_beats() {
    printf '@%03d\n' $((($1 + 3600) % 86400 * 10 / 864))
}

gadget_status() {
    to_beats "$(date +%s)"
}
