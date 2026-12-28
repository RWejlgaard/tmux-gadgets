. "$ROOT/lib/fun.sh"

NAME="Tide"
LABEL="TIDE:"
CATEGORY="Fun"
ABOUT="The sea rises as your disk fills. It's high tide when the disk is full."
MENU="The beach"
MENU_SIZE=58x18
SETTINGS=(
    "warn|Yellow from (%)|number|80"
    "crit|Red from (%)|number|90"
)

# Prints "<% full> <coming in, going out or still>", going by the samples of the last day
tide() {
    local percent used
    read -r used percent < <(df -Pk / | awk 'NR == 2 { print $3 / 1048576, $5 + 0 }')
    [ -n "$percent" ] || return
    [ -n "$(find "$STATE_DIR/samples/disk" -mmin -10 2>/dev/null)" ] || record "$used"
    echo "$percent $(cat "$STATE_DIR/samples/disk" "$STATE_DIR/samples/$GADGET" 2>/dev/null | awk -v now="$(date +%s)" -v used="$used" '
        now - $1 < 86400 && (!first || $1 < first) { first = $1; old = $2 }
        END { change = used - old; print ((!first || (change < 0.2 && change > -0.2)) ? "still" : (change > 0 ? "coming in" : "going out")) }')"
}

gadget_status() {
    local percent way waves="" i colour
    read -r percent way < <(tide)
    [ -n "$way" ] || return
    for ((i = 0; i < 6; i++)); do [ $((i * 100)) -lt $((percent * 6)) ] && waves+="≈" || waves+="~"; done
    colour=$(level "$percent")
    paint "${colour/green/blue}" "$waves $way"
}
