. "$ROOT/lib/fun.sh"

NAME="Idle tycoon"
LABEL="PROFIT:"
CATEGORY="Fun"
ABOUT="A game that earns money with the time that your processor has nothing to do."
MENU="Your company, and what you can buy for it"
MENU_SIZE=70x20
SETTINGS=(
    "currency|Currency|text|£"
)

# <name>|<first price in pence>|<pence a second>
COMPANY=("Intern|1500|2" "Coffee machine|10000|12" "Spare core|75000|70" "Server in a cupboard|500000|400"
    "Rack|4000000|2600" "Data centre|35000000|18000" "Cloud region|300000000|120000" "Moon base|2500000000|800000")

# The state has "<time> <pence>" and then how many you have of each. Sets money, owned and
# rate, which is in pence a second while the processor is idle.
load_company() {
    local i entry per
    time=$(date +%s) money=0 owned=() rate=10
    { read -r time money line < "$(state_file)"; } 2>/dev/null
    read -ra owned <<< "$line"
    for ((i = 0; i < ${#COMPANY[@]}; i++)); do
        entry=${COMPANY[$i]} per=${entry##*|}
        owned[i]=${owned[$i]:-0}
        rate=$((rate + owned[i] * per))
    done
    idle=$(value_of cpu)
    idle=$((100 - ${idle:-0}))
    [ "$idle" -lt 0 ] && idle=0
    rate=$((rate * idle / 100))
}

save_company() {
    echo "$time $money ${owned[*]}" | save_state
}

# Adds what was earned since the last time, for 8 hours at most
earn() {
    local now elapsed
    now=$(date +%s) elapsed=$(($(date +%s) - time))
    [ "$elapsed" -gt 28800 ] && elapsed=28800
    [ "$elapsed" -gt 0 ] && money=$((money + rate * elapsed))
    time=$now
}

# amount <pence>: like £4.10 or £1.2M
amount() {
    awk -v p="$1" -v c="$(setting currency)" 'BEGIN {
        p /= 100
        if (p >= 1e12) printf "%s%.1fT\n", c, p / 1e12
        else if (p >= 1e9) printf "%s%.1fB\n", c, p / 1e9
        else if (p >= 1e6) printf "%s%.1fM\n", c, p / 1e6
        else if (p >= 1e4) printf "%s%.1fK\n", c, p / 1e3
        else printf "%s%.2f\n", c, p
    }'
}

gadget_status() {
    local time money line="" owned rate idle
    load_company
    if [ -z "$NO_RECORD" ]; then
        earn
        save_company
    fi
    plain "$(amount "$rate")/s"
}
