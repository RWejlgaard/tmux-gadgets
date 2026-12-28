. "$ROOT/lib/fun.sh"

NAME="Bingo"
LABEL="BINGO:"
CATEGORY="Fun"
ABOUT="A new card every day, with things that will go wrong."
MENU="Mark what has happened"
MENU_SIZE=80x24

SQUARES=("It was DNS" "Works on my machine" "Full disk" "Merge conflict" "Flaky test" "Expired cert" "Off by one" "Wrong branch"
    "Forgot to save" "Typo in config" "Time zones" "npm install" "Permission denied" "Force push" "Stale cache" "Quick question"
    "You're muted" "Docs outdated" "Missing comma" "Out of memory" "Wrong terminal" "Laptop at 3%" "Rate limited" "Read the logs twice"
    "YAML" "Can you see my screen?" "One more meeting" "Sudo again" "Port in use" "Undefined" "Rebuild it all" "Slow Wi-Fi"
    "Broken symlink" "Friday deploy" "Todo from 2019" "Tabs, not spaces" "Hidden character" "Lost SSH key" "Turned it off and on" "Update required")

# Sets card to the numbers of today's squares
deal() {
    local seed i j swap deck=()
    seed=$(number_for "bingo $(id -un) $(date +%Y-%m-%d)")
    for ((i = 0; i < ${#SQUARES[@]}; i++)); do deck+=("$i"); done
    card=()
    for ((i = 0; i < 25; i++)); do
        seed=$(((seed * 1103515245 + 12345) % 2147483648))
        j=$((i + seed / 65536 % (${#deck[@]} - i)))
        swap=${deck[$i]} deck[i]=${deck[$j]} deck[j]=$swap
        card+=("${deck[$i]}")
    done
}

# Sets marks to 25 times 0 or 1. The one in the middle is free.
load_marks() {
    local date="" marked=""
    { read -r date marked < "$(state_file)"; } 2>/dev/null
    [ "$date" = "$(date +%Y-%m-%d)" ] && [ "${#marked}" -eq 25 ] || marked=0000000000001000000000000
    marks=$marked
}

# Prints how many there are in the best line
best_line() {
    local line at count best=0
    for line in "0 1 2 3 4" "5 6 7 8 9" "10 11 12 13 14" "15 16 17 18 19" "20 21 22 23 24" "0 5 10 15 20" "1 6 11 16 21" \
        "2 7 12 17 22" "3 8 13 18 23" "4 9 14 19 24" "0 6 12 18 24" "4 8 12 16 20"; do
        count=0
        for at in $line; do count=$((count + ${marks:$at:1})); done
        [ "$count" -gt "$best" ] && best=$count
    done
    echo "$best"
}

gadget_status() {
    local marks best
    load_marks
    best=$(best_line)
    if [ "$best" -eq 5 ]; then paint green "you win!"; else echo "$best of 5"; fi
}
