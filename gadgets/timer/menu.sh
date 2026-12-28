FOOTER="w work   b break   m minutes   space pause   x stop   q close"

draw() {
    local state left length what bar="" i
    read_timer
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    case "$state" in
        running|paused)
            for ((i = 0; i < 40; i++)); do
                [ $((i * length)) -lt $(((length - left) * 40)) ] && bar+="█" || bar+="░"
            done
            printf '  %s   %s%s%s%s\n\n  %s\n' "$what" "$BOLD" "$(clock_time "$left")" "$RESET" "$([ "$state" = paused ] && echo ", paused")" "$bar"
            ;;
        done) printf '  %s is over.\n' "$what" ;;
        *) printf '  It is not running.\n' ;;
    esac
    printf '\n  %sWork is %s minutes, a break %s%s\n' "$DIM" "$(setting work)" "$(setting break)" "$RESET"
}

# start <minutes> <name>
start() {
    echo "running $(($(date +%s) + $1 * 60)) $(($1 * 60)) $2" | save_state
}

on_key() {
    local state left length what
    read_timer
    case "$1" in
        w) start "$(setting work)" Work ;;
        b) start "$(setting break)" Break ;;
        m)
            ask "How many minutes?" && [[ "$ANSWER" =~ ^[0-9]{1,4}$ ]] && start "$((10#$ANSWER))" "The time"
            ;;
        Space)
            case "$state" in
                running) echo "paused $left $length $what" | save_state ;;
                paused) echo "running $(($(date +%s) + left)) $length $what" | save_state ;;
            esac
            ;;
        x) rm -f "$(state_file)" ;;
    esac
}

REFRESH=1
ui_loop
