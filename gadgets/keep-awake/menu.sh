LIST_ENTER="choose"

header() {
    local pid="" end="" text=""
    read -r pid end text < <(awake)
    if [ -z "$pid" ]; then printf '  Your computer can go to sleep.'
    elif [ "$end" = 0 ]; then printf '  Your computer stays awake %s.' "$text"
    else printf '  Your computer stays awake for %s.' "$(long_duration $((end - $(date +%s))))"; fi
}

items() {
    local pane pid args
    [ -n "$(awake)" ] && printf 'off\t1\tLet it sleep\n'
    printf '%s\t\t%s\n' "for 3600" "For an hour" "for 7200" "For 2 hours" "for 28800" "For 8 hours" "always" "Until you turn it off"
    printf '\t\tUntil this is done\n'
    while read -r pane pid args; do
        # Not the shell itself, or this menu
        [[ "$args" =~ ^-?([^ ]*/)?(ba|z|fi|da|k|a)?sh( |$) ]] && continue
        printf 'until %s %s\t2\t%s\n' "$pid" "${args%% *}" "$args"
    done < <(pane_processes)
}

# keep <end> <text> <command...>: runs that for as long as it has to stay awake
keep() {
    local end=$1 text=$2 tool command
    shift 2
    turn_off
    if [ "$OS" = Darwin ]; then
        set -- caffeinate -i -s "$@"
    else
        tool=$(command -v systemd-inhibit || command -v elogind-inhibit) || { NOTICE="It needs systemd-inhibit."; return; }
        set -- "$tool" --what=idle:sleep --who=tmux-gadgets --why="tmux gadget" "$@"
    fi
    # tmux runs it, because what this menu runs stops when the menu closes
    # shellcheck disable=SC2016 # it's for the other shell
    printf -v command '%q ' sh -c 'echo "$$ $1 $2" > "$3"; shift 3; exec "$@" </dev/null >/dev/null 2>&1' sh "$end" "$text" "$(state_file)" "$@"
    tmux run-shell -b "$command"
    sleep 0.5
    [ -n "$(awake)" ] || NOTICE="That is not allowed here."
}

turn_off() {
    local pid=""
    read -r pid _ < <(awake)
    [ -n "$pid" ] || return
    # The command it runs as well
    pkill -P "$pid" 2>/dev/null
    kill "$pid" 2>/dev/null
    : | save_state
}

on_choose() {
    local what value name
    read -r what value name <<< "$1"
    case "$what" in
        off) turn_off ;;
        for) keep $(($(date +%s) + value)) "" sleep "$value" ;;
        always) keep 0 "until you turn it off" sleep 31536000 ;;
        until)
            # shellcheck disable=SC2016 # it's for the other shell
            keep 0 "until ${name##*/} is done" sh -c 'while kill -0 "$1" 2>/dev/null; do sleep 5; done' sh "$value"
            ;;
    esac
}

list_menu
