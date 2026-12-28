. "$ROOT/lib/fun.sh"

NAME="Days since"
CATEGORY="Fun"
ABOUT="A safety sign for the mistake of your choice."
MENU="The sign, and start over when it has happened again"
MENU_SIZE=50x16
SETTINGS=(
    "what|Days since|text|the last incident"
)

# The state has "<date> <longest>"
days_since() {
    local date="" longest=0 days
    { read -r date longest < "$(state_file)"; } 2>/dev/null
    if [ -z "$date" ]; then
        date=$(date +%Y-%m-%d)
        [ -n "$NO_RECORD" ] || echo "$date 0" | save_state
    fi
    days=$(($(day_number "$(date +%Y-%m-%d)") - $(day_number "$date")))
    [ "$days" -gt "${longest:-0}" ] && longest=$days
    echo "$days ${longest:-0}"
}

gadget_status() {
    local days
    read -r days _ < <(days_since)
    paint "$([ "$days" -eq 0 ] && echo red || echo green)" "$days $([ "$days" -eq 1 ] && echo day || echo days) since $(plain "$(setting what)")"
}
