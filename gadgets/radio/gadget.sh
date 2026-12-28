. "$ROOT/lib/fun.sh"

NAME="Radio"
LABEL="ON AIR"
CATEGORY="Fun"
ABOUT="A pretend station that reads the news of your status bar."
MENU="The news"
MENU_SIZE=70x20

show_name() {
    local hour
    hour=$(date +%H)
    pick $((10#$hour / 3)) "night shift" "the small hours" "morning build" "coffee break" "lunch queue" "afternoon merge" "rush hour" "late log"
}

gadget_status() {
    show_name
}
