. "$ROOT/lib/system.sh"

NAME="Fleet"
LABEL="FLEET:"
CATEGORY="Network"
ABOUT="Load, memory and disk of your other computers, over SSH. Fill in which ones, like web-1 admin@web-2."
MENU="The numbers of each computer, and connect to it"
MENU_SIZE=76x20
NEEDS="SSH keys that work without typing a password"
SETTINGS=(
    "hosts|Computers, separated by spaces|text|"
    "every|Check every (seconds)|number|60"
    "warn|Yellow from (% memory or disk)|number|85"
    "crit|Red from (% memory or disk)|number|95"
)

# shellcheck disable=SC2016 # it is for the other shell
# Runs on the other computer. Prints "<load> <cores> <% memory> <% disk>".
FLEET_SCRIPT='
load=$(uptime | sed "s/.*averages*: *//; s/,* .*//; s/,/./")
cores=$(getconf _NPROCESSORS_ONLN)
disk=$(df -Pk / | awk "NR == 2 { print \$5 + 0 }")
if [ -r /proc/meminfo ]; then
    memory=$(awk "/^MemTotal/ { t = \$2 } /^MemAvailable/ { a = \$2 } END { printf \"%d\", (t - a) * 100 / t }" /proc/meminfo)
else
    memory=$(memory_pressure 2>/dev/null | awk -F": " "/free percentage/ { print 100 - \$2 }")
fi
echo "fleet $load $cores ${memory:-0} $disk"
'

# ask_host <host>: prints "<host> up <load> <cores> <memory> <disk>" or "<host> down"
ask_host() {
    local answer
    answer=$(with_timeout 15 ssh -n -o BatchMode=yes -o ConnectTimeout=5 "$1" "$FLEET_SCRIPT" 2>/dev/null | awk '$1 == "fleet" && NF == 5 { print $2, $3, $4, $5; exit }')
    [ -n "$answer" ] && echo "$1 up $answer" || echo "$1 down"
}

fleet() {
    local hosts=() host
    while read -r host; do hosts+=("$host"); done < <(host_list)
    [ "${#hosts[@]}" -gt 0 ] && "${1:-cached}" "$(setting every)" all_at_once ask_host "${hosts[@]}"
}

gadget_status() {
    local total down worst host what
    read -r total down worst host what < <(fleet | awk '
        $2 == "down" { down++; name = $1 }
        $5 + 0 > worst { worst = $5; host = $1; what = "memory" }
        $6 + 0 > worst { worst = $6; host = $1; what = "disk" }
        END { print NR, down + 0, worst + 0, (down == 1 ? name : (host == "" ? "-" : host)), what }')
    [ "${total:-0}" -eq 0 ] && return
    if [ "$down" -eq 1 ]; then paint red "$host down"
    elif [ "$down" -gt 1 ]; then paint red "$down of $total down"
    elif [ "$worst" -ge "$(setting warn)" ]; then paint "$(level "$worst")" "$host $what $worst%"
    else paint green "$total"
    fi
}
