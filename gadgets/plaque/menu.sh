page() {
    local time name first=1
    while read -r time name; do
        if [ -n "$first" ]; then
            coloured 220 '  ╔══════════════════════════════╗'; echo
            coloured 220 "$(printf '  ║ ★ %-26s ║' "$name")"; echo
            coloured 220 "$(printf '  ║ %-28s ║' "  $(long_duration "$time") without a break")"; echo
            coloured 220 '  ╚══════════════════════════════╝'; echo; echo
            first=""
        else
            printf '  %-26s %s\n' "${name:0:26}" "$(long_duration "$time")"
        fi
    done < <(cached 300 list_veterans)
}

show_page
