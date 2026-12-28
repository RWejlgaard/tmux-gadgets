details() {
    local busy used total temp name
    read -r busy used total temp name < <(cached 5 record_gpu)
    [ -z "$busy" ] && return
    printf '  %sCard%s %s' "$DIM" "$RESET" "$name"
    [ "$used" != - ] && printf '   %sMemory%s %s' "$DIM" "$RESET" "$(human $((used * 1048576)))"
    [ "$total" != - ] && printf ' of %s' "$(human $((total * 1048576)))"
    [ "$temp" != - ] && printf '   %sTemperature%s %s°C' "$DIM" "$RESET" "$temp"
    printf '\n\n'
    has nvidia-smi && nvidia-smi --query-compute-apps=used_memory,process_name --format=csv,noheader 2>/dev/null |
        sort -rn | head -n 8 | sed 's/^/  /; s/, /  /'
}

graph_menu
