. "$ROOT/lib/fun.sh"

NAME="Hold music"
CATEGORY="Fun"
ABOUT="Plays while a command in one of your panes takes longer than ten minutes."
MENU="Your place in the queue"
MENU_SIZE=60x15
SETTINGS=(
    "after|Commands that take longer than (minutes)|number|10"
)

LYRICS=("♪ your call is important ♪" "♪ please stay on the line ♪" "♪ doo doo doo dee doo ♪" "♪ all our threads are busy ♪" "♪ thank you for waiting ♪")

# Prints "<seconds> <command>" for each one. The gadget for jobs knows how to see that, and
# keeps its notes under the name of this one.
list_waiting() (
    minimum=$(($(setting after) * 60))
    load_gadget jobs || exit
    GADGET=hold-music SETTING_after=$minimum
    update_jobs | awk -v now="$(date +%s)" '$4 == "-" { print now - $3, $2 }' | sort -rn
)

gadget_status() {
    [ -n "$(list_waiting)" ] && pick $(($(date +%s) / 10)) "${LYRICS[@]}"
}
