LIST_ENTER="diff"
FOOTER="l log   f fetch   q close"
LIST_EMPTY="Nothing has changed."

find_repo || LIST_EMPTY="The pane isn't in a git repository."

header() {
    # Written out, a ~ would turn into the path again
    local tilde="~"
    [ -n "$REPO" ] || return
    printf '  %s  %s%s%s\n\n' "$(branch_name)" "$DIM" "${REPO/#"$HOME"/$tilde}" "$RESET"
    read_git log -n 4 --format='%h%x09%<(46,trunc)%s%x09%cr' 2>/dev/null |
        awk -F'\t' -v dim="$DIM" -v reset="$RESET" '{ printf "  %s%s%s %s %s%s%s\n", dim, $1, reset, $2, dim, $3, reset }'
}

items() {
    local entry code path colour
    [ -n "$REPO" ] || return
    # Ends each file with a zero byte, so that any name works
    while IFS= read -r -d '' entry; do
        code=${entry:0:2} path=${entry:3}
        # What it was called before comes after it
        case "$code" in R*|C*) IFS= read -r -d '' _ ;; esac
        case "$path" in *[[:cntrl:]]*) continue ;; esac
        case "$code" in
            '??') colour=8 code=new ;;
            *U*|AA|DD) colour=1 code=conflict ;;
            ' '*) colour=3 code=changed ;;
            *' ') colour=2 code=staged ;;
            *) colour=3 code="staged, changed" ;;
        esac
        printf '%s\t%s\t%-15s  %s\n' "$path" "$colour" "$code" "$path"
    done < <(read_git status --porcelain=v1 -z 2>/dev/null)
}

on_choose() {
    if read_git ls-files --error-unmatch -- ":/$1" >/dev/null 2>&1; then
        if read_git rev-parse --verify --quiet HEAD >/dev/null; then
            in_window Diff git -C "$REPO" -c core.pager="less -R" diff HEAD -- ":/$1"
        fi
        in_window Diff git -C "$REPO" -c core.pager="less -R" diff --cached -- ":/$1"
    elif [ -d "$REPO/$1" ]; then
        NOTICE="It's a new folder."
    else
        in_window Diff git -C "$REPO" -c core.pager="less -R" diff --no-index -- /dev/null "$1"
    fi
}

on_item() {
    [ -n "$REPO" ] || return
    case "$1" in
        l) in_window Log git -C "$REPO" -c core.pager="less -R" log --graph --stat ;;
        # Without a terminal to ask for a password in
        f) act "Fetching..." env GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND="ssh -o BatchMode=yes" git -C "$REPO" fetch && NOTICE="Fetched." ;;
    esac
}

REFRESH=3
list_menu
