LIST_ENTER="console"
FOOTER="s start/stop   p pause   r reboot   f force off   q close"
LIST_EMPTY="There are no virtual machines."

items() {
    local program state name colour
    while read -r program state name; do
        case "$state" in
            running) colour=2 ;;
            paused) colour=3 ;;
            crashed) colour=1 ;;
            *) colour=8 ;;
        esac
        printf '%s %s\t%s\t%-36s %-10s %s\n' "$program" "$name" "$colour" "${name:0:36}" "$state" "$program"
    done < <(list_vms 2>/dev/null)
}

# control <program> <start|shutdown|pause|resume|reboot|kill> <name>
control() {
    case "$1:$2" in
        virsh:start) run_virsh start --domain "$3" ;;
        virsh:shutdown) run_virsh shutdown --domain "$3" ;;
        virsh:pause) run_virsh suspend --domain "$3" ;;
        virsh:resume) run_virsh resume --domain "$3" ;;
        virsh:reboot) run_virsh reboot --domain "$3" ;;
        virsh:kill) run_virsh destroy --domain "$3" ;;
        vbox:start) VBoxManage startvm "$3" ;;
        vbox:shutdown) VBoxManage controlvm "$3" acpipowerbutton ;;
        vbox:pause) VBoxManage controlvm "$3" pause ;;
        vbox:resume) VBoxManage controlvm "$3" resume ;;
        vbox:reboot) VBoxManage controlvm "$3" reset ;;
        vbox:kill) VBoxManage controlvm "$3" poweroff ;;
        utm:start|utm:resume) "$UTMCTL" start "$3" ;;
        utm:shutdown) "$UTMCTL" stop --request "$3" ;;
        utm:pause) "$UTMCTL" suspend "$3" ;;
        utm:kill) "$UTMCTL" stop --force "$3" ;;
        parallels:start|parallels:resume) prlctl "$2" "$3" ;;
        parallels:shutdown) prlctl stop "$3" ;;
        parallels:pause) prlctl pause "$3" ;;
        parallels:reboot) prlctl restart "$3" ;;
        parallels:kill) prlctl stop "$3" --kill ;;
        *) echo "$1 can't do that from here."; return 1 ;;
    esac
}

state_of() {
    list_vms 2>/dev/null | awk -v id="$1" '{ state = $2; $0 = $0; sub(/ [a-z]+ /, " ") } $0 == id { print state; exit }'
}

on_choose() {
    local program=${1%% *} name=${1#* }
    [ "$(state_of "$1")" = running ] || { NOTICE="It isn't running."; return; }
    case "$program" in
        virsh)
            in_window_wait "$name" env LC_ALL=C virsh --connect "$(setting uri)" console --domain "$name"
            ;;
        utm) in_window_wait "$name" "$UTMCTL" attach "$name" ;;
        *) NOTICE="$program has no console for the terminal." ;;
    esac
}

on_item() {
    local program=${2%% *} name=${2#* } state
    [ -n "$2" ] || return
    state=$(state_of "$2")
    case "$1:$state" in
        s:running) act "Asking $name to shut down..." control "$program" shutdown "$name" && NOTICE="Asked $name to shut down." ;;
        s:paused|p:paused) act "Resuming $name..." control "$program" resume "$name" ;;
        s:*) act "Starting $name..." control "$program" start "$name" ;;
        p:running) act "Pausing $name..." control "$program" pause "$name" ;;
        r:running)
            confirm "Reboot $name?" && act "Rebooting $name..." control "$program" reboot "$name"
            ;;
        f:running|f:paused|f:crashed)
            confirm "Pull the plug on $name? It can lose data." && act "Stopping $name..." control "$program" kill "$name"
            ;;
        [prf]:*) NOTICE="It isn't running." ;;
    esac
}

list_menu
