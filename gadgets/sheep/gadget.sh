. "$ROOT/lib/fun.sh"

NAME="Sheep"
LABEL="SHEEP:"
CATEGORY="Fun"
ABOUT="Counts your sleeping processes."
MENU="Count along"
MENU_SIZE=50x15

count_sheep() {
    { ps -A -o stat= 2>/dev/null || ps -o stat; } | grep -c '^[SI]'
}

gadget_status() {
    count_sheep
}
