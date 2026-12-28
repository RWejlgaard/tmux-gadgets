LIST_ENTER="logs"
FOOTER="s start/stop   r restart   e shell   x remove   q close"
LIST_EMPTY="There are no containers."

ENGINE=$(engine) || LIST_EMPTY="Install podman, docker or nerdctl first."
STATUS="" CONTAINER=""

items() {
    local id name status image colour
    [ -z "$ENGINE" ] && return
    while IFS=$'\t' read -r id name status image; do
        case "$status" in
            *unhealthy*|Restarting*) colour=1 ;;
            *aused*) colour=3 ;;
            Up*) colour=2 ;;
            *) colour=8 ;;
        esac
        printf '%s\t%s\t%-24s %-26s %s\n' "$id" "$colour" "${name:0:24}" "${status:0:26}" "${image##*/}"
    done < <(list_containers "$ENGINE" 2>/dev/null)
}

# look_up <id>: sets CONTAINER to its name and STATUS to its status
look_up() {
    IFS=$'\t' read -r _ CONTAINER STATUS _ < <(list_containers "$ENGINE" 2>/dev/null | awk -F'\t' -v id="$1" '$1 == id')
    [ -n "$CONTAINER" ]
}

on_choose() {
    look_up "$1" && in_window_wait "$CONTAINER" "$ENGINE" logs --follow --tail 500 "$1"
}

on_item() {
    [ -n "$2" ] && look_up "$2" || return
    case "$1" in
        s)
            case "$STATUS" in
                *aused*) act "Resuming $CONTAINER..." "$ENGINE" unpause "$2" ;;
                Up*|Restarting*) act "Stopping $CONTAINER..." "$ENGINE" stop "$2" ;;
                *) act "Starting $CONTAINER..." "$ENGINE" start "$2" ;;
            esac
            ;;
        r) act "Restarting $CONTAINER..." "$ENGINE" restart "$2" ;;
        e)
            case "$STATUS" in
                Up*) in_window "$CONTAINER" "$ENGINE" exec -it "$2" sh -c 'command -v bash >/dev/null && exec bash; exec sh' ;;
                *) NOTICE="It isn't running." ;;
            esac
            ;;
        x)
            case "$STATUS" in
                Up*|Restarting*) NOTICE="Stop it first." ;;
                *) confirm "Remove $CONTAINER and everything in it?" && act "Removing $CONTAINER..." "$ENGINE" rm "$2" ;;
            esac
            ;;
    esac
}

list_menu
