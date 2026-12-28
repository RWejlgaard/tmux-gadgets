. "$ROOT/lib/fun.sh"

NAME="Rival"
LABEL="VS"
CATEGORY="Fun"
ABOUT="An uptime contest with another computer of yours, over SSH."
MENU="The score"
MENU_SIZE=54x14
NEEDS="An SSH key that works without typing a password"
SETTINGS=(
    "hosts|The other computer|text|"
)

# Prints how long it has been on
ask_rival() {
    # shellcheck disable=SC2016 # it's for the shell over there
    with_timeout 15 ssh -n -o BatchMode=yes -o ConnectTimeout=5 "$1" \
        'if [ -r /proc/uptime ]; then cut -d . -f 1 /proc/uptime; else echo $(($(date +%s) - $(sysctl -n kern.boottime | sed "s/^{ sec = //; s/,.*//"))); fi' 2>/dev/null |
        grep -E '^[0-9]+$'
}

# Prints "<name> <its uptime>"
rival() {
    local host time
    host=$(host_list | head -n 1)
    [ -n "$host" ] || return
    time=$(cached 600 ask_rival "$host")
    [ -n "$time" ] && echo "${host#*@} $time"
}

gadget_status() {
    local name="" time="" days
    read -r name time < <(rival)
    [ -n "$name" ] || return
    days=$((($(uptime_seconds) - time) / 86400))
    if [ "$days" -gt 0 ]; then echo "$name: $(paint green "+$days days")"
    elif [ "$days" -lt 0 ]; then echo "$name: $(paint red "$days days")"
    else echo "$name: a tie"; fi
}
