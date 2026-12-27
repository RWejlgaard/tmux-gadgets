# Connects to the access point with the given BSSID, and asks for the password if
# there is none saved.

ssid=""
while IFS= read -r line; do
    line=${line#*:}; line=${line#*:}; line=${line#*:}
    [ "${line:0:17}" = "$1" ] && ssid=${line:18}
done < <(list_networks no)

if [ -n "$ssid" ]; then
    printf '\n  Connecting to %s...\n\n' "${ssid//[[:cntrl:]]/}"
    # Uses the saved connection if there is one. --ask makes nmcli prompt for a
    # missing password itself, which keeps it out of the process list.
    if nmcli --ask device wifi connect "$ssid"; then
        sleep 1
        exit
    fi
else
    printf '\n  That network is no longer in range.\n'
fi
printf '\n  Press any key to close.'
IFS= read -rsn1 _
