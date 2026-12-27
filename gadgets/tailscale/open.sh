# A tmux menu of the exit nodes, and of the machines if it's given "machines"

# change <argument...>: the menu command that runs tailscale with these arguments
change() {
    run_script change "$CLIENT" "${MENU_X:--}" "$@"
}

# Sets KEY to the number of an item, for the first nine
number_key() {
    KEY=""
    [ "$1" -le 9 ] && KEY=$1
}

main_menu() {
    local -a items=()
    local address name online node own="" using="" count=0 usable=0 room mark
    room=$(menu_room 7)
    while read -r address name online node; do
        [ -z "$own" ] && own=$address
        [ "$node" = - ] && continue
        [ "$node" = current ] && using=1
        count=$((count + 1))
        [ "$count" -gt "$room" ] && continue
        mark=" "; [ "$node" = current ] && mark="●"
        if [ "$online" = online ]; then
            usable=$((usable + 1))
            number_key "$usable"
            items+=("$mark $name" "$KEY" "$(change set "--exit-node=$address")")
        else
            # The hyphen makes tmux disable it
            items+=("-$mark $name  offline" "" "")
        fi
    done < <(list_machines)

    if [ "$count" -gt 0 ]; then
        mark="●"; [ -n "$using" ] && mark=" "
        items+=("$mark No exit node" 0 "$(change set --exit-node=)")
    else
        items+=("-No exit nodes" "" "")
    fi
    items+=("" "Machines" m "$(run_script open "$CLIENT" "${MENU_X:--}" machines)")
    [ -n "$own" ] && items+=("Copy own address" c "$(copy "$own")")
    items+=("Turn Tailscale off" o "$(change down)")
    show_menu "Exit node" "${items[@]}"
}

copy() {
    echo "set-buffer -w $1 ; display-message 'Copied $1'"
}

# The ones that are online, apart from this one
machines_menu() {
    local -a items=()
    local address name online count=0 room
    room=$(menu_room 1)
    while read -r address name online _; do
        [ "$online" = online ] || continue
        count=$((count + 1))
        [ "$count" -gt "$room" ] && continue
        number_key "$count"
        items+=("$name" "$KEY" "$(run_script open "$CLIENT" "${MENU_X:--}" machine "$address" "$name")")
    done < <(list_machines | tail -n +2)
    [ "$count" -eq 0 ] && items+=("-No other machines are online" "" "")
    show_menu "Machines" "${items[@]}"
}

# machine_menu <address> <name>
machine_menu() {
    show_menu "$2" \
        "Connect with SSH" s "new-window -n $2 'ssh $2'" \
        "Copy address" c "$(copy "$1")" \
        "Copy name" n "$(copy "$2")"
}

if [ ! -x "$TAILSCALE" ]; then
    tmux display-message -c "$CLIENT" "Tailscale is not installed"
elif [ "$1" = machines ]; then
    machines_menu
elif [ "$1" = machine ]; then
    machine_menu "$2" "$3"
else
    case "$(tailscale_state)" in
        on) main_menu ;;
        # Shows a link and waits until it's used, so it needs a window
        login) show_menu "Tailscale" "Log in" l "$(open_script login 76x20)" ;;
        *) show_menu "Tailscale" "Turn Tailscale on" o "$(change up --timeout=20s)" ;;
    esac
fi
