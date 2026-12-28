. "$ROOT/lib/fun.sh"

NAME="Ticker"
CATEGORY="Fun"
ABOUT="Your computer as a stock ticker: the last five minutes compared to the hour before."
MENU="The market"
MENU_SIZE=64x16
NEEDS="The CPU, memory and temperature gadgets for their history. Without them it takes its own"

# Prints "<name> <now> <change in tenths> <lowest> <highest>" for each
quotes() {
    local gadget name
    for gadget in cpu mem temp; do
        case "$gadget" in cpu) name=CPU ;; mem) name=RAM ;; temp) name=TEMP ;; esac
        # This takes a sample if there is no new one
        value_of "$gadget" >/dev/null
        tail -n 2000 "$STATE_DIR/samples/$gadget" 2>/dev/null | awk -v now="$(date +%s)" -v name="$name" '
            now - $1 < 300 { new += $2; n++ }
            now - $1 < 3900 {
                if (now - $1 >= 300) { old += $2; o++ }
                if (low == "" || $2 < low) low = $2
                if ($2 > high) high = $2
            }
            END { if (n) printf "%s %.0f %.0f %s %s\n", name, new / n, o ? (new / n - old / o) * 10 : 0, low, high }'
    done
}

# change <tenths>: like ▲ 4.2%
change() {
    local size=${1#-}
    if [ "$1" -gt 0 ]; then echo "▲ $((size / 10)).$((size % 10))"
    elif [ "$1" -lt 0 ]; then echo "▼ $((size / 10)).$((size % 10))"
    else echo "= 0.0"; fi
}

gadget_status() {
    local name _ tenths out="" colour
    while read -r name _ tenths _; do
        [ "$name" = TEMP ] && continue
        colour=default
        [ "$tenths" -gt 0 ] && colour=green
        [ "$tenths" -lt 0 ] && colour=red
        out+="${out:+  }$name $(paint "$colour" "$(change "$tenths")%")"
    done < <(quotes)
    [ -n "$out" ] && printf '%s\n' "$out"
}
