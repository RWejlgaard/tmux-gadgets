GRAPH_UNIT="°C"

details() {
    command -v sensors >/dev/null 2>&1 || return
    sensors 2>/dev/null | awk '
        NF == 0 { chip = ""; next }
        chip == "" { chip = $1; next }
        /^[^:]+: +\+?-?[0-9.]+ *(°C|C|RPM)/ {
            name = $0; sub(/:.*/, "", name)
            value = $0; sub(/^[^:]+: +\+?/, "", value); sub(/ *\(.*/, "", value); sub(/ +$/, "", value)
            printf "  %-32s %-14s %s\n", chip, name, value
        }' | head -n "$1"
}

graph_menu
