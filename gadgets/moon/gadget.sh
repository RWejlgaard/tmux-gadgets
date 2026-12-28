. "$ROOT/lib/fun.sh"

NAME="Moon"
LABEL="MOON:"
CATEGORY="Time"
ABOUT="The phase of the moon."
MENU="What it looks like, and when the sun rises and sets"
MENU_SIZE=54x20
SETTINGS=(
    "place|Latitude and longitude, like 55.7,12.6|text|"
)

# Prints "<part of the way to the next new moon, of 1000> <% that is lit>"
phase() {
    awk -v now="$(date +%s)" 'BEGIN {
        # Since the new moon of 6 January 2000
        part = (now - 947182440) / 86400 / 29.530588853; part -= int(part)
        printf "%.0f %.0f\n", part * 1000, (1 - cos(part * 6.283185307)) * 50
    }'
}

gadget_status() {
    local part lit
    read -r part lit < <(phase)
    if [ "$lit" -le 1 ]; then echo new
    elif [ "$lit" -ge 99 ]; then paint yellow full
    elif [ "$part" -lt 500 ]; then echo "waxing, $lit%"
    else echo "waning, $lit%"; fi
}
