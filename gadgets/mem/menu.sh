details() {
    if [ -r /proc/meminfo ]; then
        awk -v dim="$DIM" -v reset="$RESET" '
            { v[$1] = $2 / 1048576 }
            END {
                printf "  %sUsed%s %.1fG of %.1fG   %sCached%s %.1fG   %sSwap%s %.1fG of %.1fG\n\n", dim, reset,
                    v["MemTotal:"] - v["MemAvailable:"], v["MemTotal:"], dim, reset, v["Cached:"],
                    dim, reset, v["SwapTotal:"] - v["SwapFree:"], v["SwapTotal:"]
            }' /proc/meminfo
    fi
    # Added up by name, since browsers and the like run many processes
    ps -Ao rss=,comm= 2>/dev/null | awk '
        { kb = $1; $1 = ""; name = substr($0, 2); sub(/^.*\//, "", name); sum[name] += kb; n[name]++ }
        END { for (p in sum) printf "%d\t%s\t%d\n", sum[p], p, n[p] }' |
        sort -rn | head -n 8 |
        awk -F'\t' '{ printf "  %6.0fM  %s%s\n", $1 / 1024, substr($2, 1, 45), ($3 > 1 ? " (" $3 ")" : "") }'
}

graph_menu
