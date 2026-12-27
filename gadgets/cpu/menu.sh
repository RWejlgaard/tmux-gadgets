# CPU use per process over the last second. top needs that second to measure, so
# it runs in the background and shows up on the next redraw.
sample_processes() {
    if [ "$OS" = "Darwin" ]; then
        ps -Aceo pcpu,comm -r 2>/dev/null | awk 'NR > 1 { p = $1; $1 = ""; print p "\t" substr($0, 2) }'
    else
        top -b -w 200 -n 2 -d 1 2>/dev/null | awk '
            $1 == "PID" { block++; next }
            block == 2 && $9 > 0 && $12 != "top" { p = $9; for (i = 12; i <= NF; i++) name = (i == 12 ? $i : name " " $i); print p "\t" name }'
    fi | head -n 8 > "$TMP/procs.new"
    mv "$TMP/procs.new" "$TMP/procs" 2>/dev/null
}

details() {
    if [ ! -d "$TMP/sampling" ]; then
        mkdir "$TMP/sampling"
        { sample_processes; rmdir "$TMP/sampling"; } 2>/dev/null &
    fi
    printf '  %sLoad%s %s   %sCores%s %s\n\n' "$DIM" "$RESET" \
        "$(uptime | sed 's/.*averages*: *//')" "$DIM" "$RESET" "$(getconf _NPROCESSORS_ONLN)"
    if [ -f "$TMP/procs" ]; then
        awk -F'\t' '{ printf "  %6s%%  %s\n", $1, substr($2, 1, 50) }' "$TMP/procs"
    else
        printf '  %sMeasuring processes...%s\n' "$DIM" "$RESET"
    fi
}

graph_menu
