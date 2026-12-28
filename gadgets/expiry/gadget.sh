. "$ROOT/lib/system.sh"

NAME="Expiry dates"
LABEL="EXPIRES:"
CATEGORY="Network"
ABOUT="The next thing to run out: certificates of websites, domains, and dates of your own."
MENU="All of them, with the days that are left"
MENU_SIZE=70x20
NEEDS="openssl for certificates, whois for domains"
SETTINGS=(
    "sites|Certificates of, like example.com|text|"
    "domains|Domains, like example.com|text|"
    "dates|Own dates, like passport=2030-01-31|text|"
    "warn|Yellow from (days before)|number|30"
    "crit|Red from (days before)|number|7"
)

# check_site <host[:port]>: prints "<yyyy-mm-dd or -> cert <name>"
check_site() {
    local host=${1%:*} port=443
    [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*(:[0-9]+)?$ ]] || return
    [[ "$1" = *:* ]] && port=${1##*:}
    # notAfter=Jan  5 12:00:00 2027 GMT
    with_timeout 10 openssl s_client -connect "$host:$port" -servername "$host" </dev/null 2>/dev/null |
        openssl x509 -noout -enddate 2>/dev/null | awk -v name="$1" '
            /^notAfter=/ {
                sub(/^notAfter=/, "")
                month = (index("JanFebMarAprMayJunJulAugSepOctNovDec", $1) + 2) / 3
                date = sprintf("%04d-%02d-%02d", $4, month, $2)
            }
            END { print (date == "" ? "-" : date), "cert", name }'
}

check_domain() {
    [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]] || return
    with_timeout 15 whois "$1" 2>/dev/null </dev/null | awk -v name="$1" '
        tolower($0) ~ /(expir[a-z]*( date| on)?|paid-till|renewal date|validity) *[:.]/ &&
            match($0, /[0-9][0-9][0-9][0-9][-.\/][0-9][0-9][-.\/][0-9][0-9]/) && date == "" {
                date = substr($0, RSTART, RLENGTH); gsub(/[.\/]/, "-", date)
            }
        END { print (date == "" ? "-" : date), "domain", name }'
}

check_expiry() {
    local list=() word
    while IFS= read -r word; do list+=("$word"); done < <(words "$(setting sites)")
    [ "${#list[@]}" -gt 0 ] && has openssl && all_at_once check_site "${list[@]}"
    # Servers for whois don't like many questions at once
    has whois && words "$(setting domains)" | while IFS= read -r word; do check_domain "$word"; done
    return 0
}

# Prints "<days left or -> <cert|domain|date> <name>", with the first one to run out first
list_expiry() {
    local date kind name now time
    now=$(date +%s)
    {
        words "$(setting dates)" | sed -n 's/^\([^=]*\)=\([0-9-]*\)$/\2 date \1/p'
        [ -n "$(setting sites)$(setting domains)" ] && cached 21600 check_expiry "$(setting sites)" "$(setting domains)"
    } | while read -r date kind name; do
        time=$(epoch "$date")
        # What's left of today counts as 0
        echo "$([ -n "$time" ] && echo $(((time + 86399 - now) / 86400)) || echo -) $kind $name"
    done | sort -n
}

gadget_status() {
    local days kind name
    read -r days kind name < <(list_expiry | grep -v '^- ')
    [ -n "$days" ] && [ "$days" -le "$(setting warn)" ] || return
    name=$(plain "$name")
    [ "$kind" = date ] || name="$kind of $name"
    if [ "$days" -lt 0 ]; then paint red "$name has expired"
    elif [ "$days" -eq 0 ]; then paint red "$name today"
    elif [ "$days" -eq 1 ]; then paint red "$name tomorrow"
    else paint "$(level "$days")" "$name in $days days"
    fi
}
