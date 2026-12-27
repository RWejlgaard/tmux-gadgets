# A tmux menu of the networks in range. Scans first if it's given "rescan".

MAX_NETWORKS=15

message() {
    tmux display-message -c "$CLIENT" -d "${2:-3000}" "$1"
}

signal_bars() {
    if [ "$1" -ge 75 ]; then echo "▂▄▆█"
    elif [ "$1" -ge 50 ]; then echo "▂▄▆ "
    elif [ "$1" -ge 25 ]; then echo "▂▄  "
    else echo "▂   "
    fi
}

menu_macos() {
    local dev power_label power_state
    dev=$(wifi_device)
    if networksetup -getairportpower "$dev" 2>/dev/null | grep -q ": On"; then
        power_label="Turn Wi-Fi off" power_state=off
    else
        power_label="Turn Wi-Fi on" power_state=on
    fi
    show_menu "Wi-Fi" \
        "$power_label" o "run-shell -b 'networksetup -setairportpower $dev $power_state'" \
        "Wi-Fi settings" s "run-shell -b 'open x-apple.systempreferences:com.apple.wifi-settings-extension'"
}

menu() {
    if [ "$OS" = "Darwin" ]; then
        menu_macos
        return
    fi
    if ! command -v nmcli >/dev/null 2>&1; then
        message "nmcli (NetworkManager) is not installed"
        return
    fi
    if [ "$(nmcli radio wifi 2>/dev/null)" != "enabled" ]; then
        show_menu "Wi-Fi" "Turn Wi-Fi on" o "run-shell -b 'nmcli radio wifi on'"
        return
    fi

    local networks
    networks=$(list_networks no)
    # NetworkManager forgets networks it hasn't seen for a while, often leaving
    # only the connected one. Scanning takes seconds, so only wait when there's
    # nothing to choose from; otherwise refresh the list for next time.
    if [ "$1" = "rescan" ] || [ "$(printf '%s\n' "$networks" | grep -c .)" -le 1 ]; then
        message "Scanning for Wi-Fi networks..." 15000
        networks=$(list_networks yes)
        message " " 1
    else
        nmcli device wifi rescan >/dev/null 2>&1 &
    fi

    # tmux won't open a menu that is taller than the client
    local height max=$MAX_NETWORKS
    height=$(tmux display-message -c "$CLIENT" -p '#{client_height}')
    [ $((height - 8)) -lt "$max" ] && max=$((height - 8))

    local -a items=()
    local seen=$'\n' count=0 connected="" rest in_use signal security bssid ssid name mark key lock
    while IFS= read -r rest; do
        in_use=${rest%%:*}; rest=${rest#*:}
        signal=${rest%%:*}; rest=${rest#*:}
        security=${rest%%:*}; rest=${rest#*:}
        bssid=${rest:0:17}
        ssid=${rest:18}
        [ -z "$ssid" ] && continue
        # The BSSID ends up in a command, so accept nothing else
        [[ "$bssid" =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]] || continue
        [ "$in_use" = "*" ] && connected=1
        # One entry per network: the connected or strongest access point is first
        case "$seen" in *$'\n'"$ssid"$'\n'*) continue ;; esac
        seen+="$ssid"$'\n'
        count=$((count + 1))
        [ "$count" -gt "$max" ] && continue

        name=$(plain "$ssid")
        [ "${#name}" -gt 28 ] && name="${name:0:27}…"
        mark=" "; [ "$in_use" = "*" ] && mark="●"
        lock=${security:-open}
        key=""; [ "$count" -le 9 ] && key=$count
        while [ "${#name}" -lt 28 ]; do name+=" "; done
        items+=("$mark $name $(signal_bars "$signal")  $lock" "$key"
            "$(open_script connect 60x9 "$bssid")")
    done <<< "$networks"

    [ "$count" -eq 0 ] && items+=("-No networks found" "" "")
    items+=("" "Rescan" r "$(run_script open "$CLIENT" "${MENU_X:--}" rescan)")
    [ -n "$connected" ] && items+=("Disconnect" d "$(run_script disconnect)")
    command -v nmtui >/dev/null 2>&1 &&
        items+=("Edit connections" e "$(open_script edit 80x30)")
    items+=("Turn Wi-Fi off" o "run-shell -b 'nmcli radio wifi off'")

    show_menu "Wi-Fi" "${items[@]}"
}

menu "$@"
