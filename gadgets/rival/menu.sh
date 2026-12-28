page() {
    local name="" time="" mine most
    [ -n "$(host_list)" ] || { echo "Fill in the other computer in the settings."; return; }
    read -r name time < <(rival)
    [ -n "$name" ] || { checking ask_rival && echo "Checking..." || echo "It doesn't answer. That counts as a win."; return; }
    mine=$(uptime_seconds) most=$((time > $(uptime_seconds) ? time : $(uptime_seconds)))
    score "$(uname -n | cut -d . -f 1)" "$mine" "$most"
    score "$name" "$time" "$most"
    echo
    if [ "$mine" -gt "$time" ]; then echo "You're winning. Whatever you do, don't update the kernel."
    else echo "You're losing. The other one could use a new kernel."; fi | fold -s -w 46
}

# score <name> <uptime> <most>
score() {
    local bar
    printf -v bar '%*s' $(($2 * 20 / ($3 + 1) + 1)) ""
    printf '%-14s %s %s\n' "${1:0:14}" "$(coloured 3 "${bar// /█}")" "$(duration "$2")"
}

show_page
