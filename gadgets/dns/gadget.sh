. "$ROOT/lib/system.sh"

NAME="DNS"
LABEL="DNS:"
CATEGORY="Network"
ABOUT="How long it takes to look up a name. Because it's always DNS."
MENU="History, compared with public servers"
MENU_SIZE=76x24
NEEDS="dig, drill, or getent"
SETTINGS=(
    "name|Name to look up|text|example.com"
    "every|Check every (seconds)|number|30"
    "warn|Yellow from (ms)|number|200"
    "crit|Red from (ms)|number|600"
)

milliseconds() {
    local now
    now=$(date +%s%N)
    # Not every date knows %N, but then this is Linux with busybox
    if [[ "$now" =~ ^[0-9]{19}$ ]]; then echo "${now:0:13}"
    else awk '{ printf "%.0f\n", $1 * 1000 }' /proc/uptime; fi
}

# look_up <name> [server]: prints the milliseconds, or - if it didn't work
look_up() {
    local before after
    [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || return
    if has dig; then
        # NXDOMAIN is an answer too
        LC_ALL=C dig +tries=1 +time=3 ${2:+"@$2"} "$1" 2>/dev/null | awk '
            /status: (NOERROR|NXDOMAIN)/ { ok = 1 }
            /Query time:/ { time = $4 }
            END { print (ok && time != "" ? time : "-") }'
    elif has drill; then
        LC_ALL=C drill ${2:+"@$2"} "$1" 2>/dev/null | awk '
            /rcode: (NOERROR|NXDOMAIN)/ { ok = 1 }
            /Query time:/ { time = $4 }
            END { print (ok && time != "" ? time : "-") }'
    elif [ -z "$2" ] && has getent; then
        before=$(milliseconds)
        with_timeout 5 getent ahostsv4 "$1" >/dev/null 2>&1 || { echo -; return; }
        after=$(milliseconds)
        echo $((after - before))
    fi
}

look_up_and_record() {
    local time
    time=$(look_up "$1")
    [ -n "$time" ] || return
    [ "$time" = - ] || record "$time"
    echo "$time"
}

gadget_status() {
    local time
    time=$(cached "$(setting every)" look_up_and_record "$(setting name)")
    [ -z "$time" ] && return
    if [ "$time" = - ]; then paint red DOWN
    elif [ "$time" -ge "$(setting warn)" ]; then paint "$(level "$time")" "slow, ${time}ms"
    else paint green "${time}ms"
    fi
}
