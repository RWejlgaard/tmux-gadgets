device=$(wifi_device)
[ -n "$device" ] && nmcli device disconnect "$device" >/dev/null 2>&1
