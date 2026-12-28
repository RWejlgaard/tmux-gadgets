LIST_ENTER="log"
FOOTER="s run it now   q close"
LIST_EMPTY="There are no timers of systemd."

items() {
    local kind unit state last next colour
    printf '\t\t   %-40s %-18s %s\n' "" "Last" "Next"
    # The ones that failed first
    while IFS=$'\t' read -r kind unit state last next; do
        case "$state" in failed) colour=1 ;; never) colour=8 ;; *) colour=2 ;; esac
        [ "$state" = never ] && last=never
        printf '%s %s\t%s\t%-40s %-18s %s\n' "$kind" "$unit" "$colour" "${unit%.service}" "$last" "$next"
    done < <(list_timers | awk -F'\t' '{ print ($3 == "failed" ? 0 : 1) "\t" $0 }' | sort -s -n -k 1,1 | cut -f 2-)
}

on_choose() {
    local kind=${1%% *} unit=${1#* }
    if [ "$kind" = user ]; then
        in_window "$unit" journalctl --user --user-unit="$unit" --lines=500 --pager-end
    else
        in_window "$unit" journalctl --unit="$unit" --lines=500 --pager-end
    fi
}

on_item() {
    local kind=${2%% *} unit=${2#* }
    [ "$1" = s ] && [ -n "$2" ] && confirm "Run $unit now?" || return
    if [ "$kind" = user ]; then
        act "Starting..." systemctl --user start --no-block "$unit" && NOTICE="Started $unit."
    else
        in_window_wait "$unit" "$(root_tool)" systemctl start --no-block "$unit"
    fi
}

list_menu
