. "$ROOT/lib/fun.sh"

NAME="Staring contest"
CATEGORY="Fun"
ABOUT="A face that stares at you. It only blinks when you look away, or so it says."
MENU="Stare back"
MENU_SIZE=46x15

gadget_status() {
    local activity
    activity=$(last_activity)
    # Nobody has typed for a while
    if [ -n "$activity" ] && [ $(($(date +%s) - activity)) -gt 60 ] && [ $(($(date +%s) / 5 % 3)) -eq 0 ]; then echo "(-_-)"; else echo "(o_o)"; fi
}
