NAME="Virtual machines"
LABEL="VMS:"
CATEGORY="Development"
ABOUT="How many virtual machines are running."
MENU="Start, stop and pause them, or open the console"
MENU_SIZE=80x22
NEEDS="virsh (libvirt), VirtualBox, or on macOS UTM or Parallels"
SETTINGS=(
    "uri|Connection for libvirt|text|qemu:///system"
)

UTMCTL=$(command -v utmctl || echo /Applications/UTM.app/Contents/MacOS/utmctl)

run_virsh() {
    LC_ALL=C virsh --quiet --connect "$(setting uri)" "$@"
}

# Prints "<program> <running|paused|off|crashed> <name>" for each machine. What it's
# given is only there to notice that the setting changed.
list_vms() {
    if command -v virsh >/dev/null 2>&1; then
        # The state can be two words, and so can the name
        run_virsh list --all </dev/null | awk 'NF >= 3 {
            state = ""
            if (sub(/ +shut off *$/, "")) state = "off"
            else if (sub(/ +(crashed|dying) *$/, "")) state = "crashed"
            else if (sub(/ +(paused|pmsuspended) *$/, "")) state = "paused"
            else if (sub(/ +(running|idle|blocked|no state|in shutdown) *$/, "")) state = "running"
            sub(/^ *[0-9-]+ +/, "")
            if (state != "") print "virsh", state, $0
        }'
    fi
    if command -v VBoxManage >/dev/null 2>&1; then
        { VBoxManage list runningvms; echo; VBoxManage list vms; } </dev/null | awk '
            /^$/ { all = 1; next }
            { name = $0; sub(/" \{[^}]*\}$/, "", name); sub(/^"/, "", name) }
            !all { running[name] = 1; next }
            { print "vbox", (name in running) ? "running" : "off", name }'
    fi
    # Asking UTM would start it
    if [ -x "$UTMCTL" ] && pgrep -x UTM >/dev/null; then
        "$UTMCTL" list </dev/null | awk 'NR > 1 && NF >= 3 {
            state = $2 == "stopped" ? "off" : ($2 == "paused" ? "paused" : "running")
            sub(/^[^ ]+ +[^ ]+ +/, "")
            print "utm", state, $0
        }'
    fi
    if command -v prlctl >/dev/null 2>&1; then
        prlctl list --all --output status,name </dev/null | awk 'NR > 1 && NF >= 2 {
            state = $1 == "stopped" ? "off" : ($1 == "paused" || $1 == "suspended" ? "paused" : "running")
            sub(/^[^ ]+ +/, "")
            print "parallels", state, $0
        }'
    fi
}

gadget_status() {
    local running crashed
    read -r running crashed < <(cached 15 list_vms "$(setting uri)" | awk '
        { n[$2]++ } END { print n["running"] + 0, n["crashed"] + 0 }')
    if [ "$crashed" -gt 0 ]; then
        paint red "$running, $crashed crashed"
    elif [ "$running" -gt 0 ]; then
        paint green "$running"
    fi
}
