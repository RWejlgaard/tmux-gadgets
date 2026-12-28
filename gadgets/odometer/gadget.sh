. "$ROOT/lib/fun.sh"

NAME="Odometer"
LABEL="SCROLLED:"
CATEGORY="Fun"
ABOUT="How far the text in your panes has scrolled, since you turned this on. It looks at how much is above each pane, and never at what you type."
MENU="In terms that you can picture"
MENU_SIZE=56x15
SETTINGS=(
    "line|Height of a line (tenths of a millimetre)|number|45"
)

# The state has the total number of lines, and then "<pane> <lines above it> <lines you've
# scrolled back>" for each pane
count_lines() {
    {
        cat "$(state_file)" 2>/dev/null
        echo ---
        tmux list-panes -a -F '#{pane_id} #{history_size} #{?scroll_position,#{scroll_position},0}' 2>/dev/null
    } | awk '
        /^---$/ { listed = 1; next }
        !listed && NF == 1 { total = $1; next }
        !listed { size[$1] = $2; back[$1] = $3; next }
        {
            if ($1 in size) {
                # Clearing a pane or reaching its limit makes it shorter
                if ($2 > size[$1]) total += $2 - size[$1]
                total += $3 > back[$1] ? $3 - back[$1] : back[$1] - $3
            }
            line[++n] = $0
        }
        END { printf "%.0f\n", total; for (i = 1; i <= n; i++) print line[i] }' | save_state
}

# Prints the distance in millimetres
distance() {
    local lines=0
    { read -r lines < "$(state_file)"; } 2>/dev/null
    echo $((${lines:-0} * $(setting line) / 10))
}

# metres <millimetres>
metres() {
    awk -v mm="$1" 'BEGIN { if (mm >= 1000000) printf "%.1f km\n", mm / 1000000; else printf "%.0f m\n", mm / 1000 }'
}

gadget_status() {
    [ -n "$NO_RECORD" ] || count_lines
    metres "$(distance)"
}
