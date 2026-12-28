NAME="Ping"
LABEL="PING:"
CATEGORY="Network"
ABOUT="How long it takes to reach a host, which tells how good the connection is."
MENU="History, lost packets, and the same for your router"
MENU_SIZE=76x22
NEEDS="ping"
SETTINGS=(
    "host|Host|text|1.1.1.1"
    "every|Measure every (seconds)|number|10"
    "warn|Yellow from (ms)|number|100"
    "crit|Red from (ms)|number|300"
)

# measure <host>: prints "<average ms> <percentage lost>", with - for the average if
# nothing came back
measure() {
    local output
    [[ "$1" =~ ^[A-Za-z0-9:][A-Za-z0-9.:_%-]*$ ]] || return
    # The options to give up sooner differ too much between systems
    output=$(LC_ALL=C ping -n -c 3 "$1" 2>/dev/null)
    printf '%s\n' "$output" | awk '
        /packet loss/ { for (i = 1; i <= NF; i++) if ($i ~ /%/) lost = $i + 0 }
        /min\/avg\/max/ { sub(/.*= */, ""); split($0, time, "/"); average = sprintf("%.0f", time[2]) }
        END { print (average == "" ? "-" : average), (lost == "" ? 100 : lost) }'
}

measure_and_record() {
    local result
    result=$(measure "$1")
    [ -n "$result" ] || return
    [ "${result%% *}" = - ] || record "${result%% *}"
    echo "$result"
}

gadget_status() {
    local average lost
    command -v ping >/dev/null 2>&1 || return
    read -r average lost < <(cached "$(setting every)" measure_and_record "$(setting host)")
    [ -z "$average" ] && return
    if [ "$average" = - ]; then
        paint red DOWN
    elif [ "$lost" -gt 0 ]; then
        paint red "${average}ms -$lost%"
    else
        paint "$(level "$average")" "${average}ms"
    fi
}
