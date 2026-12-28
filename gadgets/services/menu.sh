LIST_ENTER="log"
FOOTER="r start again   c clear   q close"
LIST_EMPTY="No services failed."

items() {
    local kind name
    while read -r kind name; do
        printf '%s %s\t1\t%-54s %s\n' "$kind" "$name" "${name:0:54}" "$kind"
    done < <(list_failed)
}

on_choose() {
    local kind=${1%% *} name=${1#* }
    # shellcheck disable=SC2016 # for the other shell
    case "$kind" in
        system) in_window "$name" journalctl --unit="$name" --lines=500 --pager-end ;;
        user) in_window "$name" journalctl --user --user-unit="$name" --lines=500 --pager-end ;;
        openrc) in_window_wait "$name" rc-service "$name" status ;;
        launchd) in_window "$name" sh -c 'launchctl print "gui/$(id -u)/$1" | less' sh "$name" ;;
    esac
}

on_item() {
    local kind=${2%% *} name=${2#* }
    [ -n "$2" ] || return
    case "$1:$kind" in
        r:system) in_window_wait "$name" "$(root_tool)" systemctl restart "$name" ;;
        r:user) act "Starting $name..." systemctl --user restart "$name" ;;
        r:openrc) in_window_wait "$name" "$(root_tool)" rc-service "$name" restart ;;
        r:launchd) act "Starting $name..." launchctl kickstart -k "gui/$(id -u)/$name" ;;
        # Forgets that it failed
        c:system) in_window_wait "$name" "$(root_tool)" systemctl reset-failed "$name" ;;
        c:user) act "Clearing..." systemctl --user reset-failed "$name" ;;
        c:openrc) in_window_wait "$name" "$(root_tool)" rc-service "$name" zap ;;
    esac
    recheck 30 list_failed
}

list_menu
