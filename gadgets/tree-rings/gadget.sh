. "$ROOT/lib/fun.sh"

NAME="Tree rings"
LABEL="UP:"
CATEGORY="Fun"
ABOUT="How long your computer has been on, with a ring for every month."
MENU="The whole tree"
MENU_SIZE=50x20

gadget_status() {
    local days rings left="" right="" i
    days=$(($(uptime_seconds) / 86400))
    rings=$((days / 30 + 1))
    [ "$rings" -gt 8 ] && rings=8
    for ((i = 1; i < rings; i++)); do left+="(" right+=")"; done
    echo "$left(o)$right $days $([ "$days" -eq 1 ] && echo day || echo days)"
}
