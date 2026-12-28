. "$ROOT/lib/fun.sh"

NAME="Coin"
LABEL="COIN:"
CATEGORY="Fun"
ABOUT="Settles tabs versus spaces, and everything else."
MENU="Flip it"
MENU_SIZE=46x16
SETTINGS=(
    "heads|Heads is|text|tabs"
    "tails|Tails is|text|spaces"
)

# The state has "<heads or tails> <number of heads> <number of tails>"
gadget_status() {
    local side=heads
    { read -r side _ < "$(state_file)"; } 2>/dev/null
    echo "($side)"
}
