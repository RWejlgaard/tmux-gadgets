. "$ROOT/lib/fun.sh"

NAME="Snow"
CATEGORY="Fun"
ABOUT="Snow that gathers on the status bar in December, and melts in January."
MENU="Look outside"
MENU_SIZE=66x20
SETTINGS=(
    "always|All year|on,off|off"
    "width|Width|number|16"
)

# How much there is, from 0 to 31
depth() {
    local month day
    read -r month day <<< "$(date '+%m %d')"
    case "$month" in
        12) echo "$((10#$day))" ;;
        01) echo $((31 - 10#$day)) ;;
        *) [ "$(setting always)" = on ] && echo 15 || echo 0 ;;
    esac
}

gadget_status() {
    local depth i out="" now
    depth=$(depth)
    [ "$depth" -gt 0 ] || return
    now=$(($(date +%s) / 5))
    for ((i = 0; i < $(setting width); i++)); do
        # Any numbers that look like chance do. What has settled stays where it is.
        if [ $((i * 7919 % 31)) -lt $((depth / 2)) ]; then out+=$(pick $((i * 31)) _ . ▁)
        elif [ $(((i * 13 + now * 7) * 7919 % 97)) -lt $((depth + 10)) ]; then out+=$(pick $((i + now)) '*' . "'")
        else out+=" "; fi
    done
    paint white "$out"
}
