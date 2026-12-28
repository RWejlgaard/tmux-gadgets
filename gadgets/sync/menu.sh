LIST_ENTER="open a window there"
FOOTER="r check again   q close"
LIST_EMPTY="No files were changed in two places."
LIST_CHECK=list_conflicts

header() {
    local percent left
    read -r percent left < <(cached 10 ask_syncthing)
    case "$percent" in
        '') printf '  Checking...' ;;
        -) printf '  Syncthing is not running.' ;;
        *) printf '  %s%% is synced, %s left' "$percent" "$(human "${left:-0}")" ;;
    esac
}

items() {
    local path tilde="~"
    while IFS= read -r path; do
        printf '%s\t1\t%s\n' "$path" "${path/#"$HOME"/$tilde}"
    done < <(cached 600 list_conflicts)
}

on_choose() {
    tmux new-window -c "${1%/*}"
    exit 0
}

on_item() {
    [ "$1" = r ] && recheck 600 list_conflicts
}

list_menu
