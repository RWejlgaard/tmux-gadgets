. "$ROOT/lib/system.sh"

NAME="Timer"
LABEL="FOCUS:"
CATEGORY="Time"
ABOUT="A countdown, for a pomodoro or for the pasta. It tells you when the time is up."
MENU="Start, pause and stop it"
MENU_SIZE=68x14
SETTINGS=(
    "work|Work (minutes)|number|25"
    "break|Break (minutes)|number|5"
    "idle|When it isn't running|show,hide|show"
)

# The file has "<running|paused|done> <end, or seconds left if it's paused> <length> <name>"
read_timer() {
    local file
    file=$(state_file)
    state=idle left=0 length=0 what=""
    { read -r state left length what < "$file"; } 2>/dev/null
    [ "$state" = running ] || return
    left=$((left - $(date +%s)))
    [ "$left" -gt 0 ] && return
    state="done" left=0
    # Another client may have seen it end already
    if mkdir "$file.ended" 2>/dev/null; then
        echo "done 0 $length $what" | save_state
        rmdir "$file.ended"
        notify "$what is over"
    fi
}

# clock_time <seconds>
clock_time() {
    printf '%d:%02d\n' $(($1 / 60)) $(($1 % 60))
}

gadget_status() {
    local state left length what
    read_timer
    case "$state" in
        running) paint "$([ "$what" = Break ] && echo green || echo yellow)" "$(clock_time "$left")" ;;
        paused) echo "$(clock_time "$left") paused" ;;
        done) paint red "$what is over" ;;
        *) [ "$(setting idle)" = show ] && echo off ;;
    esac
}
