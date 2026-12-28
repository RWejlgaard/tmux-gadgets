. "$ROOT/lib/system.sh"

NAME="Out of memory"
LABEL="KILLED:"
CATEGORY="System"
ABOUT="Tells that Linux ran out of memory, and which program it stopped because of that."
MENU="What was stopped and when"
MENU_SIZE=70x16
NEEDS="Linux, and permission to read the kernel log"
SETTINGS=(
    "hours|Show for (hours)|number|24"
)

# Prints "<time> <program>" for each one, the last one first
list_killed() {
    [ "$OS" = Linux ] || return 1
    if has journalctl; then
        journalctl --boot=all _TRANSPORT=kernel --since="-$(setting hours) hours" --output=short-unix --no-pager --quiet 2>/dev/null
    else
        # In seconds since the computer was turned on
        dmesg 2>/dev/null | awk -v started=$(($(date +%s) - $(uptime_seconds))) '
            match($0, /^\[ *[0-9]+/) { print started + substr($0, 2, RLENGTH - 1), $0 }'
    fi | awk '
        # ... Out of memory: Killed process 4242 (postgres) total-vm:...
        /Killed process [0-9]+ \(/ {
            time = int($1); name = $0
            sub(/.*Killed process [0-9]+ \(/, "", name); sub(/\).*/, "", name)
            print time, name
        }' | sort -rn
}

killed() {
    local seen=0
    { read -r seen < "$(state_file)"; } 2>/dev/null
    cached 60 list_killed "$(setting hours)" | awk -v seen="$seen" -v from=$(($(date +%s) - $(setting hours) * 3600)) '$1 > seen + 0 && $1 > from'
}

gadget_status() {
    local name="" count
    read -r _ name < <(killed)
    [ -n "$name" ] || return
    count=$(killed | grep -c .)
    paint red "$(plain "$name")$([ "$count" -gt 1 ] && echo " +$((count - 1))")"
}
