. "$ROOT/lib/fun.sh"

NAME="Slot machine"
LABEL="SLOTS:"
CATEGORY="Fun"
ABOUT="Spin it. The jackpot is nothing."
MENU="Spin"
MENU_SIZE=44x17

SYMBOLS=(7 ♥ ♦ ♣ ♠ ★)

# The state has "<spins> <wins> <first> <second> <third>"
gadget_status() {
    local spins=0 wins=0 a=0 b=1 c=2
    { read -r spins wins a b c < "$(state_file)"; } 2>/dev/null
    if [ "$a" = "$b" ] && [ "$b" = "$c" ]; then paint green "${SYMBOLS[$a]} ${SYMBOLS[$b]} ${SYMBOLS[$c]}"
    else echo "${SYMBOLS[$a]} ${SYMBOLS[$b]} ${SYMBOLS[$c]}"; fi
}
