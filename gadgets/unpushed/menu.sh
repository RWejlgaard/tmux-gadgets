LIST_ENTER="open a window there"
FOOTER="r check again   q close"
LIST_EMPTY="Everything is pushed."
LIST_CHECK=list_repos

items() {
    local commits changes path what tilde="~"
    while IFS=$'\t' read -r what path; do
        commits=${what%% *} changes=${what##* }
        case "$commits" in
            -) what="no remote" ;;
            0) what="" ;;
            1) what="1 commit" ;;
            *) what="$commits commits" ;;
        esac
        [ "$changes" != 0 ] && what+="${what:+, }$changes changed"
        printf '%s\t%s\t%-26s %s\n' "$path" "$([ "$commits" = 0 ] && echo 8 || echo 3)" "$what" "${path/#"$HOME"/$tilde}"
    done < <(repos)
}

on_choose() {
    tmux new-window -c "$1"
    exit 0
}

on_item() {
    [ "$1" = r ] && recheck $(($(setting every) * 60)) list_repos "$(setting folders)" "$(setting depth)" "$(setting changes)"
}

list_menu
