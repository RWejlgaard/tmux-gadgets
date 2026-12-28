details() {
    local kind name
    printf '  %s%-12s %10s %10s %10s%s\n' "$DIM" "Waiting for" "10s" "1m" "5m" "$RESET"
    for kind in cpu memory io; do
        name=$kind
        [ "$kind" = io ] && name=disk
        awk -v name="$name" '$1 == "some" {
            for (i = 2; i <= 4; i++) sub(/.*=/, "", $i)
            printf "  %-12s %9.1f%% %9.1f%% %9.1f%%\n", name, $2, $3, $4
        }' "/proc/pressure/$kind" 2>/dev/null
    done
}

graph_menu
