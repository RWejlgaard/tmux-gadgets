. "$ROOT/lib/fun.sh"

NAME="Apology"
CATEGORY="Fun"
ABOUT="Your computer says sorry after it crashed, or after it stopped a program because the memory was full."
MENU="What happened, and forgive it"
MENU_SIZE=64x15
NEEDS="Permission to read the system log"
SETTINGS=(
    "hours|Show for (hours)|number|24"
)

# Prints "<time> <what>" for the last thing to be sorry about
find_regret() {
    {
        # The gadget for running out of memory knows about that
        (hours=$(setting hours); load_gadget oom && SETTING_hours=$hours && list_killed) | sed -E 's/^([0-9]+) (.*)/\1 I ran out of memory and stopped \2/'
        if [ "$OS" = Darwin ]; then
            find /Library/Logs/DiagnosticReports -name '*.panic' -mtime -2 2>/dev/null | while IFS= read -r file; do
                echo "$(file_time "$file") I crashed"
            done
        elif has journalctl && [ "$(uptime_seconds)" -lt $(($(setting hours) * 3600)) ]; then
            # The log says it's stopped if the computer was turned off the normal way
            journalctl --boot=-1 --lines=30 --output=short-unix --no-pager --quiet 2>/dev/null | awk '
                { time = int($1) }
                /Journal stopped|Received SIGTERM|Shutting down|Reached target.*(Power|Reboot|Shutdown)/ { fine = 1 }
                END { if (time && !fine) print time, "I crashed" }'
        fi
    } | sort -rn | head -n 1
}

regret() {
    local seen=0
    { read -r seen < "$(state_file)"; } 2>/dev/null
    cached 300 find_regret "$(setting hours)" | awk -v seen="$seen" -v from=$(($(date +%s) - $(setting hours) * 3600)) '$1 > seen + 0 && $1 > from'
}

clock_of() {
    if [ "$OS" = Darwin ]; then date -r "$1" +%H:%M; else date -d "@$1" +%H:%M; fi
}

gadget_status() {
    local time=""
    read -r time _ < <(regret)
    [ -n "$time" ] && paint yellow "sorry about earlier ($(clock_of "$time"))"
}
