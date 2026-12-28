GRAPH_UNIT="M"
GRAPH_ZOOM=10
GRAPH_COLOUR=4

# "<process> <read> <written> <name>" for each process that says so, which without being
# root are only your own
process_counters() {
    awk '
        FNR == 1 { split(FILENAME, path, "/"); pid = path[3] }
        $1 == "read_bytes:" { r[pid] = $2 }
        $1 == "write_bytes:" { print pid, r[pid], $2 }' /proc/[0-9]*/io 2>/dev/null
}

# Since the last redraw
details() {
    [ -d /proc/self ] || return
    process_counters > "$TMP/io.new"
    if [ -f "$TMP/io" ]; then
        printf '  %s%10s %10s%s\n' "$DIM" "Reads/s" "Writes/s" "$RESET"
        awk -v seconds="$REFRESH" '
            NR == FNR { r[$1] = $2; w[$1] = $3; next }
            $1 in r { a = ($2 - r[$1]) / seconds; b = ($3 - w[$1]) / seconds; if (a + b > 0) printf "%.0f %.0f %.0f %s\n", a + b, a, b, $1 }
        ' "$TMP/io" "$TMP/io.new" | sort -rn | head -n $(($1 > 8 ? 8 : $1 - 1)) | while read -r _ a b pid; do
            printf '  %10s %10s  %s\n' "$(human "$a")" "$(human "$b")" "$(cat "/proc/$pid/comm" 2>/dev/null)"
        done
    else
        printf '  %sMeasuring...%s\n' "$DIM" "$RESET"
    fi
    mv "$TMP/io.new" "$TMP/io"
}

graph_menu
