. "$ROOT/lib/system.sh"

NAME="Hosts"
LABEL="HOSTS:"
CATEGORY="Network"
ABOUT="Whether your servers are up. Fill in which ones: a name or address, or name:port to try a port instead of ping."
MENU="State of each host, connect with SSH"
MENU_SIZE=66x22
NEEDS="ping, unless all hosts have a port"
SETTINGS=(
    "hosts|Hosts, separated by spaces|text|"
    "every|Check every (seconds)|number|30"
)

# try_port <host> <port>: gives up after 3 seconds
try_port() {
    local pid timer result
    (exec 3<> "/dev/tcp/$1/$2") >/dev/null 2>&1 &
    pid=$!
    (sleep 3; kill "$pid") >/dev/null 2>&1 &
    timer=$!
    wait "$pid" 2>/dev/null
    result=$?
    kill "$timer" 2>/dev/null
    return "$result"
}

# check_host <host>: prints "<host> <up|down> [milliseconds]"
check_host() {
    local host=${1#*@} time
    # More than one colon is an IPv6 address
    if [[ "$host" =~ ^([^:]+):([0-9]+)$ ]]; then
        try_port "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" && echo "$1 up" || echo "$1 down"
        return
    fi
    time=$(LC_ALL=C ping -n -c 2 "$host" 2>/dev/null |
        awk '/min\/avg\/max/ { sub(/.*= */, ""); split($0, time, "/"); printf "%.0f", time[2] }')
    [ -n "$time" ] && echo "$1 up $time" || echo "$1 down"
}

hosts_state() {
    local -a hosts=()
    local host
    while read -r host; do hosts+=("$host"); done < <(host_list)
    [ "${#hosts[@]}" -gt 0 ] && cached "$(setting every)" all_at_once check_host "${hosts[@]}"
}

gadget_status() {
    local host state count=0 up=0 down=""
    while read -r host state _; do
        count=$((count + 1))
        if [ "$state" = up ]; then up=$((up + 1)); else down=$host; fi
    done < <(hosts_state)
    [ "$count" -eq 0 ] && return
    if [ "$up" -eq "$count" ]; then
        paint green "$count"
    elif [ "$up" -eq $((count - 1)) ]; then
        paint red "$down"
    else
        paint red "$up/$count"
    fi
}
