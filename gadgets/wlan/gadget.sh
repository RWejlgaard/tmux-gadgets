NAME="Wi-Fi"
LABEL="WLAN:"
CATEGORY="Network"
ABOUT="Whether Wi-Fi is on or off."
MENU="Network selector"
NEEDS="NetworkManager on Linux"

gadget_status() {
    local on=1
    if [ "$OS" = "Darwin" ]; then
        networksetup -getairportpower "$(wifi_device)" 2>/dev/null | grep -q ": On" || on=0
    else
        rfkill list wifi 2>/dev/null | grep -q "blocked: yes" && on=0
    fi
    if [ "$on" = 1 ]; then
        paint green ON
    else
        paint red OFF
    fi
}

wifi_device() {
    local device
    if [ "$OS" = "Darwin" ]; then
        device=$(networksetup -listallhardwareports 2>/dev/null | awk '/Wi-Fi/{ getline; print $2; exit }')
        echo "${device:-en0}"
    else
        nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '$2 == "wifi" && $3 ~ /^connected/ { print $1; exit }'
    fi
}

# Prints "<*| >:<signal>:<security>:<bssid>:<ssid>". The SSID comes last because
# it's the only field that can contain a colon, apart from the fixed-width BSSID.
# The connected access point comes first, then the strongest.
list_networks() {
    nmcli -t -e no -f IN-USE,SIGNAL,SECURITY,BSSID,SSID device wifi list --rescan "$1" 2>/dev/null |
        sort -t : -k 1,1r -k 2,2nr
}
