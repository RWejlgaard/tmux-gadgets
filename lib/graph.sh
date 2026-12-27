# A menu with a graph of what the gadget passed to record.

GRAPH_UNIT="%"
GRAPH_DECIMALS=0
# The graph goes from 0 to 100. If this is set it zooms in on the values instead,
# but not further than to a difference of this much.
GRAPH_ZOOM=""
# The colour comes from the "warn" and "crit" settings, unless this is set to the
# number of a colour
GRAPH_COLOUR=""

RANGES=(900 3600 21600 86400 604800)
RANGE_NAMES=(15m 1h 6h 24h 7d)
range=1

# graph_menu: runs the menu. Calls these functions if they exist:
#   details <rows>   prints what goes below the graph
#   on_key <key>     for keys other than the ones that change the period
graph_menu() {
    FOOTER="${FOOTER%q close}←→ or click to change period   q close"
    ui_loop graph_frame graph_key graph_click
}

graph_frame() {
    local i
    printf '\n  '
    for ((i = 0; i < ${#RANGES[@]}; i++)); do
        if [ "$i" -eq "$range" ]; then
            printf '%s %-3s %s ' "$REV" "${RANGE_NAMES[$i]}" "$RESET"
        else
            printf '%s %-3s %s ' "$DIM" "${RANGE_NAMES[$i]}" "$RESET"
        fi
    done
    # The title goes on the right
    printf '%s%*s%s\n\n' "$BOLD" $((COLS - 34)) "$NAME" "$RESET"
    draw_graph 8 $((COLS - 13))
    declare -f details >/dev/null && details $((ROWS > 16 ? ROWS - 15 : 1))
}

graph_range() {
    [ "$1" -ge 0 ] && [ "$1" -lt "${#RANGES[@]}" ] && range=$1
}

graph_key() {
    case "$1" in
        Left|h) graph_range $((range - 1)) ;;
        Right|l) graph_range $((range + 1)) ;;
        [1-5]) graph_range $(($1 - 1)) ;;
        *) declare -f on_key >/dev/null && on_key "$1" ;;
    esac
}

# The periods are on the second line, 6 columns each, after a margin of 2
graph_click() {
    [ "$2" -eq 2 ] && [ "$1" -gt 2 ] && graph_range $((($1 - 3) / 6))
}

draw_graph() {
    local rows=$1 cols=$2 span=${RANGES[$range]}
    # record leaves at least 4 seconds between samples
    tail -n $((span / 4 + 2)) "$STATE_DIR/samples/$GADGET" 2>/dev/null |
    awk -v now="$(date +%s)" -v span="$span" -v rows="$rows" -v cols="$cols" \
        -v warn="$(setting warn)" -v crit="$(setting crit)" -v unit="$GRAPH_UNIT" \
        -v decimals="$GRAPH_DECIMALS" -v zoom="$GRAPH_ZOOM" -v fixed="$GRAPH_COLOUR" \
        -v from="${RANGE_NAMES[$range]}" '
        function fmt(v) { return sprintf("%." (decimals + 0) "f%s", v, unit) }
        function pad(s, w, n) {
            # The degree sign is one column, but two bytes in some awks
            n = length(s); if (s ~ /°/ && length("°") > 1) n--
            while (n++ < w) s = " " s
            return s
        }
        function colour(v) {
            if (fixed != "" || warn == "" || crit == "") return fixed != "" ? fixed : 4
            if (crit + 0 < warn + 0) return v <= crit + 0 ? 1 : (v <= warn + 0 ? 3 : 2)
            return v >= crit + 0 ? 1 : (v >= warn + 0 ? 3 : 2)
        }
        BEGIN {
            split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", block, " ")
            width = span / cols
            end = (int(now / width) + 1) * width
            start = end - span
        }
        $1 >= start && $2 ~ /^[0-9.]+$/ {
            v = $2 + 0
            c = int(($1 - start) / width)
            sum[c] += v; n[c]++
            total += v; count++
            if (count == 1 || v < min) min = v
            if (count == 1 || v > max) max = v
            last = v
        }
        END {
            low = 0; high = 100
            if (zoom != "") {
                room = (max - min) * 0.1
                if (max - min + 2 * room < zoom + 0) room = (zoom - (max - min)) / 2
                low = min - room; high = max + room
                if (low < 0) { high -= low; low = 0 }
            }
            for (c = 0; c < cols; c++) {
                if (n[c]) { val[c] = sum[c] / n[c]; has[c] = 1; seen = c }
                # Short ranges have columns narrower than the sampling interval
                else if (seen != "" && (c - seen) * width < 30) { val[c] = val[seen]; has[c] = 1 }
            }
            for (r = rows; r >= 1; r--) {
                label = ""
                if (r == rows) label = fmt(high)
                else if (r == 1) label = fmt(low)
                else if (r == int((rows + 1) / 2)) label = fmt(low + (high - low) * (r - 0.5) / rows)
                line = "  \033[2m" pad(label, 7) " │\033[0m"
                prev = ""
                for (c = 0; c < cols; c++) {
                    ch = " "
                    if (has[c]) {
                        level = int((val[c] - low) / (high - low) * rows * 8 + 0.5) - (r - 1) * 8
                        if (r == 1 && level < 1) level = 1
                        if (level > 8) level = 8
                        if (level > 0) {
                            ch = block[level]
                            k = colour(val[c])
                            if (k != prev) { line = line "\033[38;5;" k "m"; prev = k }
                        }
                    }
                    line = line ch
                }
                print line "\033[0m"
            }
            axis = "  \033[2m        └"
            for (c = 0; c < cols; c++) axis = axis "─"
            print axis
            printf "           -%s%" (cols - length(from) - 1) "s\033[0m\n\n", from, "now"
            if (count)
                printf "  now \033[1m%s\033[0m   avg \033[1m%s\033[0m   min \033[1m%s\033[0m   max \033[1m%s\033[0m\n\n", fmt(last), fmt(total / count), fmt(min), fmt(max)
            else
                print "  No history for this period yet.\n"
        }'
}
