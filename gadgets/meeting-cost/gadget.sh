. "$ROOT/lib/system.sh"

NAME="Call timer"
LABEL="CALL:"
CATEGORY="Time"
ABOUT="Times the call you're in, and says when it takes longer than planned. A call is when a program uses your microphone."
MENU="What it costs"
MENU_SIZE=54x13
NEEDS="Linux with pactl"
SETTINGS=(
    "planned|Planned (minutes)|number|30"
    "people|People in it|number|4"
    "rate|Costs per person per hour|number|60"
    "currency|Currency|text|£"
)

listening() {
    # The gadget that shows who uses the microphone knows how
    (load_gadget snitch && list_listeners) | grep '^MIC'
    return 0
}

# The state has "<start> <last seen>". Prints how many seconds it has lasted.
call_length() {
    local start="" last=0 now
    now=$(date +%s)
    { read -r start last < "$(state_file)"; } 2>/dev/null
    [ -n "$(cached 5 listening)" ] || return
    # Muting can look like the end
    [ -n "$start" ] && [ $((now - last)) -lt 120 ] || start=$now
    [ -n "$NO_RECORD" ] || echo "$start $now" | save_state
    echo $((now - start))
}

gadget_status() {
    local length over
    length=$(call_length)
    [ -n "$length" ] || return
    length=$((length / 60)) over=$((length - $(setting planned)))
    if [ "$over" -gt 0 ]; then paint red "${length}m, $over over"; else paint green "${length}m"; fi
}
