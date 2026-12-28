. "$ROOT/lib/system.sh"

NAME="Unpushed work"
LABEL="UNPUSHED:"
CATEGORY="Development"
ABOUT="Git repositories with commits that are only on this computer."
MENU="Which ones, and go there"
MENU_SIZE=80x22
NEEDS="git"
SETTINGS=(
    "folders|Folders to look in|text|~"
    "depth|How many folders deep|number|3"
    "changes|Also count uncommitted changes|on,off|off"
    "every|Check every (minutes)|number|10"
)

# check_repo <folder>: prints "<commits> <changed files> <tab> <folder>" if something
# is only here. The commits are - if there is nowhere to push to.
check_repo() {
    local commits=0 changes=0
    if [ -z "$(git -C "$1" remote)" ]; then
        # Without any commits there is nothing to lose yet
        git -C "$1" rev-parse --verify --quiet HEAD >/dev/null && commits=-
    else
        commits=$(git -C "$1" rev-list --count --branches --not --remotes 2>/dev/null)
    fi
    [ "$(setting changes)" = on ] &&
        changes=$(git --no-optional-locks -c core.fsmonitor=false -C "$1" status --porcelain 2>/dev/null | grep -c .)
    [ "${commits:-0}" = 0 ] && [ "$changes" = 0 ] || printf '%s %s\t%s\n' "${commits:-0}" "$changes" "$1"
}

list_repos() {
    local repo
    find_repos | while IFS= read -r repo; do
        check_repo "$repo"
    done
}

repos() {
    cached $(($(setting every) * 60)) list_repos "$(setting folders)" "$(setting depth)" "$(setting changes)"
}

gadget_status() {
    local count
    has git || return
    count=$(repos | grep -c .)
    if [ "$count" -eq 1 ]; then paint yellow "1 repo"
    elif [ "$count" -gt 1 ]; then paint yellow "$count repos"; fi
}
