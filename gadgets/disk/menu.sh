# Usage barely moves on a scale of 0 to 100%, so this shows gigabytes and zooms in
GRAPH_UNIT="G"
GRAPH_DECIMALS=1
GRAPH_ZOOM=1
GRAPH_COLOUR=4

details() {
    df -Pk 2>/dev/null | awk -v dim="$DIM" -v reset="$RESET" '
        # Real devices only, and one line for each: btrfs mounts one many times
        NR > 1 && $1 ~ /^\/dev\// && $1 !~ /^\/dev\/loop/ && !seen[$1]++ {
            mount = $6; for (i = 7; i <= NF; i++) mount = mount " " $i
            pct = $5 + 0
            k = pct >= 90 ? 1 : (pct >= 70 ? 3 : 2)
            bar = ""
            for (i = 1; i <= 20; i++) bar = bar (i <= int(pct / 5 + 0.5) ? "█" : "░")
            printf "  %-20s \033[38;5;%dm%s\033[0m %3d%%  %s%.1fG free of %.1fG%s\n", substr(mount, 1, 20), k, bar, pct, dim, $4 / 1048576, $2 / 1048576, reset
        }' | head -n "$1"
}

graph_menu
