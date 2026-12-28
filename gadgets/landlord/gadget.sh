. "$ROOT/lib/fun.sh"

NAME="Landlord"
LABEL="RENT DUE:"
CATEGORY="Fun"
ABOUT="Charges rent for every pane you have open."
MENU="The bill"
MENU_SIZE=56x20
SETTINGS=(
    "rent|Rent for a pane per day|number|12"
    "currency|Currency|text|£"
)

# Prints "<panes> <session>" for each one
list_tenants() {
    tmux list-panes -a -F '#{?#{@gadgets-menu},,#{session_name}}' 2>/dev/null | grep . | sort | uniq -c | awk '{ n = $1; $1 = ""; sub(/^ /, ""); print n, $0 }'
}

paid() {
    [ "$(cat "$(state_file)" 2>/dev/null)" = "$(date +%Y-%m-%d)" ]
}

gadget_status() {
    local count
    paid && return
    count=$(list_tenants | awk '{ n += $1 } END { print n + 0 }')
    [ "$count" -gt 0 ] && paint yellow "$count $([ "$count" -eq 1 ] && echo pane || echo panes)"
}
