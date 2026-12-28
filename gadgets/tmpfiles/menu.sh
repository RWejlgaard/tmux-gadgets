LIST_ENTER="open a window there"
FOOTER="r check again   q close"
LIST_EMPTY="No clutter."
LIST_CHECK=find_clutter

# Without one of these there is no way back, so then it only shows them
for tool in trash-put trash gio ""; do [ -n "$tool" ] && has "$tool" && { FOOTER="x trash   $FOOTER"; break; }; done

items() {
    local size path tilde="~"
    while IFS=$'\t' read -r size path; do
        [ -e "$path" ] && printf '%s\t%s\t%6s  %s\n' "$path" "$([ "$size" -gt 1048576 ] && echo 3 || echo 8)" "$(human $((size * 1024)))" "${path/#"$HOME"/$tilde}"
    done < <(cached 21600 find_clutter)
}

on_choose() {
    if [ -d "$1" ]; then open_window_in "$1"; else open_window_in "${1%/*}"; fi
}

on_item() {
    case "$1" in
        r) recheck 21600 find_clutter ;;
        x)
            [ -n "$2" ] && [ -n "$tool" ] && confirm "Put ${2##*/} in the trash?" || return
            if [ "$tool" = gio ]; then act "Moving..." gio trash "$2"; else act "Moving..." "$tool" "$2"; fi
            ;;
    esac
}

list_menu
