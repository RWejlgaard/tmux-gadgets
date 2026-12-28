. "$ROOT/lib/fun.sh"

NAME="Achievements"
CATEGORY="Fun"
ABOUT="A trophy cabinet for things you did anyway."
MENU="The cabinet"
MENU_SIZE=80x24

# <id>|<name>|<what for>. The function won knows when.
TROPHIES=(
    "first|Hello, world|Turned this on"
    "windows10|Hoarder|10 windows at once"
    "windows25|Dragon|25 windows at once"
    "sessions5|Many lives|5 sessions at once"
    "panes6|Mosaic|6 panes in one window"
    "zoom|Tunnel vision|Zoomed in on a pane"
    "sync|Choirmaster|Typed in several panes at once"
    "buffers20|Magpie|Copied 20 things"
    "scroll|Archaeologist|Scrolled back 1,000 lines"
    "gadgets15|Christmas tree|15 gadgets on the status bar"
    "own|Inventor|Made a gadget of your own"
    "folder|Tidy|Put gadgets in a folder"
    "night|Night owl|Here between 2 and 4 at night"
    "early|Early bird|Here between 5 and 6 in the morning"
    "weekend|What weekend?|Here on a Sunday morning"
    "friday13|Brave|Here on Friday the 13th"
    "newyear|Priorities|Here on New Year's Day"
    "leap|Once in four years|Here on 29 February"
    "cpu|Full steam|The processor at 100%"
    "mem|Browser user|90% of the memory in use"
    "hot|Fried egg|The processor at 90°C"
    "disk|Just one more file|The disk 95% full"
    "uptime7|Settled in|On for a week"
    "uptime30|Still here|On for a month"
    "uptime100|Do not touch|On for 100 days"
    "root3|With great power|3 root shells at once"
    "empty|Living on the edge|The battery below 5%"
    "detached|Headless|In a detached HEAD"
    "conflict|Diplomat|In the middle of a merge conflict"
    "stash|Squirrel|10 things in a git stash"
    "ssh3|Everywhere at once|3 SSH connections at once"
    "vim|Trapped|vim open in 4 panes"
)

# at_least <number> <minimum>
at_least() {
    [ "${1:-0}" -ge "$2" ] 2>/dev/null
}

lines() {
    grep -c .
}

# won <id>: whether that is the case right now
won() {
    local folder time
    time=$(date +%H)
    case "$1" in
        first) true ;;
        windows10) at_least "$(tmux list-windows -a | lines)" 10 ;;
        windows25) at_least "$(tmux list-windows -a | lines)" 25 ;;
        sessions5) at_least "$(tmux list-sessions | lines)" 5 ;;
        panes6) at_least "$(tmux list-windows -a -F '#{window_panes}' | sort -n | tail -n 1)" 6 ;;
        zoom) tmux list-windows -a -F '#{window_zoomed_flag}' | grep -q 1 ;;
        sync) tmux list-panes -a -F '#{pane_synchronized}' | grep -q 1 ;;
        buffers20) at_least "$(tmux list-buffers | lines)" 20 ;;
        scroll) at_least "$(tmux list-panes -a -F '#{scroll_position}' | sort -n | tail -n 1)" 1000 ;;
        gadgets15) at_least "$(lines < "$STATE_DIR/visible")" 15 ;;
        own) ls "$CONFIG_DIR"/gadgets/*/gadget.sh >/dev/null ;;
        folder) grep -q '^\[/\]' "$CONFIG_DIR/gadgets.conf" ;;
        night) [ "$time" = 02 ] || [ "$time" = 03 ] ;;
        early) [ "$time" = 05 ] ;;
        weekend) [ "$(date +%u)" = 7 ] && at_least "$((10#$time))" 6 && ! at_least "$((10#$time))" 10 ;;
        friday13) [ "$(date +%u-%d)" = 5-13 ] ;;
        newyear) [ "$(date +%m-%d)" = 01-01 ] ;;
        leap) [ "$(date +%m-%d)" = 02-29 ] ;;
        cpu) at_least "$(value_of cpu)" 100 ;;
        mem) at_least "$(value_of mem)" 90 ;;
        hot) at_least "$(value_of temp)" 90 ;;
        disk) at_least "$(df -Pk / | awk 'NR == 2 { print $5 + 0 }')" 95 ;;
        uptime7) at_least "$(uptime_seconds)" 604800 ;;
        uptime30) at_least "$(uptime_seconds)" 2592000 ;;
        uptime100) at_least "$(uptime_seconds)" 8640000 ;;
        root3) at_least "$( (load_gadget threat-level && root_shells) | lines)" 3 ;;
        empty) time=$(cat /sys/class/power_supply/BAT*/capacity | head -n 1); [ -n "$time" ] && ! at_least "$time" 5 ;;
        detached) folder=$(here) && [ -n "$(git -C "$folder" rev-parse --verify HEAD)" ] && ! git -C "$folder" symbolic-ref -q HEAD ;;
        conflict) folder=$(here) && [ -n "$(git -C "$folder" ls-files --unmerged)" ] ;;
        stash) folder=$(here) && at_least "$(git -C "$folder" stash list | lines)" 10 ;;
        ssh3) at_least "$( (load_gadget ssh && list_connections) | lines)" 3 ;;
        vim) at_least "$(tmux list-panes -a -F '#{pane_current_command}' | grep -cE '^n?vim?$')" 4 ;;
        *) false ;;
    esac >/dev/null 2>&1
}

here() {
    current_pane '#{pane_current_path}'
}

# Adds "<id> <date>" to the state for each new one
check_trophies() {
    local entry id had
    had=" $(cut -d ' ' -f 1 "$(state_file)" 2>/dev/null | tr '\n' ' ')"
    for entry in "${TROPHIES[@]}"; do
        id=${entry%%|*}
        [[ "$had" = *" $id "* ]] && continue
        won "$id" && echo "$id $(date +%Y-%m-%d)"
    done >> "$(state_file)"
}

gadget_status() {
    local count
    # Not every time, but it has to notice things that don't last
    [ -n "$NO_RECORD" ] || cached 20 check_trophies >/dev/null
    count=$(grep -c . "$(state_file)" 2>/dev/null)
    echo "★ ${count:-0}/${#TROPHIES[@]}"
}
