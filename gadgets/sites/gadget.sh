. "$ROOT/lib/system.sh"

NAME="Websites"
LABEL="SITES:"
CATEGORY="Network"
ABOUT="Whether your websites answer. Fill in which ones."
MENU="What each one answers and how fast, and open it"
MENU_SIZE=76x18
NEEDS="curl"
SETTINGS=(
    "sites|Addresses, like https://example.com|text|"
    "every|Check every (seconds)|number|60"
    "quiet|Hide while they all answer|on,off|off"
)

# check_site <address>: prints "<up|down> <status> <milliseconds> <address>"
check_site() {
    local address=$1 code time
    [[ "$address" = *://* ]] || address="https://$address"
    [[ "$address" =~ ^https?:// ]] || return
    # 000 is for no answer at all
    read -r code time < <(curl --silent --location --max-time 15 --output /dev/null --write-out '%{http_code} %{time_total}\n' --url "$address")
    time=$(awk -v s="${time/,/.}" 'BEGIN { printf "%.0f", s * 1000 }')
    if [[ "$code" =~ ^[23] ]]; then echo "up $code $time $address"; else echo "down ${code:-000} $time $address"; fi
}

# sites [recheck]
sites() {
    local list=() word
    while IFS= read -r word; do list+=("$word"); done < <(words "$(setting sites)")
    [ "${#list[@]}" -gt 0 ] && "${1:-cached}" "$(setting every)" all_at_once check_site "${list[@]}"
}

gadget_status() {
    local up down
    has curl || return
    read -r up down < <(sites | awk '{ n[$1]++ } END { print n["up"] + 0, n["down"] + 0 }')
    if [ "$down" -gt 0 ]; then paint red "$down down"
    elif [ "$up" -gt 0 ] && [ "$(setting quiet)" = off ]; then paint green "$up"
    fi
}
