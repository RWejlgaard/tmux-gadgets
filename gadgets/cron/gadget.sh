. "$ROOT/lib/system.sh"

NAME="Scheduled jobs"
LABEL="TIMERS:"
CATEGORY="System"
ABOUT="Scheduled jobs that failed the last time. Hidden when all went well."
MENU="When each one ran and runs again, its log, and run it now"
MENU_SIZE=90x22
NEEDS="systemd"

# timers_of <system|user>: prints "<system|user> <tab> <service> <tab> <ok|failed|never> <tab>
# <last time> <tab> <next time>" for each timer
timers_of() {
    local flag=--system
    [ "$1" = user ] && flag=--user
    {
        # Blocks of "key=value" lines, with an empty line between them
        LC_ALL=C systemctl "$flag" show --type=timer --property=Id,Unit,LastTriggerUSec,NextElapseUSecRealtime '*.timer'
        echo
        echo ---
        LC_ALL=C systemctl "$flag" show --property=Id,Result '*.service'
        echo
    } 2>/dev/null | awk -v kind="$1" '
        function short(t, part) {
            # Mon 2026-12-28 09:08:24 GMT
            if (t == "" || t == "n/a") return "-"
            split(t, part, " ")
            return part[2] " " substr(part[3], 1, 5)
        }
        /^---$/ { services = 1; next }
        /=/ { key = $0; sub(/=.*/, "", key); value = $0; sub(/^[^=]*=/, "", value); v[key] = value; next }
        /^$/ {
            if (services) { if (v["Result"] != "" && v["Result"] != "success") failed[v["Id"]] = 1 }
            else if (v["Unit"] != "") { unit[++n] = v["Unit"]; last[n] = v["LastTriggerUSec"]; next_[n] = v["NextElapseUSecRealtime"] }
            split("", v)
        }
        END {
            for (i = 1; i <= n; i++) {
                state = (unit[i] in failed) ? "failed" : (short(last[i]) == "-" ? "never" : "ok")
                print kind "\t" unit[i] "\t" state "\t" short(last[i]) "\t" short(next_[i])
            }
        }'
}

list_timers() {
    has systemctl && [ -d /run/systemd/system ] || return 1
    timers_of system
    timers_of user
}

gadget_status() {
    local count
    count=$(cached 60 list_timers | awk -F'\t' '$3 == "failed"' | grep -c .)
    [ "$count" -gt 0 ] && paint red "$count failed"
}
