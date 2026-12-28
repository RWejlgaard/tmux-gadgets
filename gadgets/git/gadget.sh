. "$ROOT/lib/system.sh"

NAME="Git"
LABEL="GIT:"
CATEGORY="Development"
ABOUT="Branch of the repository you're in: yellow with changes, and how many commits it's ahead (↑) or behind (↓)."
MENU="Changed files and what changed in them"
MENU_SIZE=80x26
NEEDS="git"
SETTINGS=(
    "length|Longest branch name|number|24"
)

# Reads a repository without writing to it, or running the monitor that its
# configuration can ask for
read_git() {
    git --no-optional-locks -c core.fsmonitor=false -C "$REPO" "$@"
}

# Sets REPO to the top folder of the repository
find_repo() {
    REPO=${1:-$(current_pane '#{pane_current_path}')}
    [ -n "$REPO" ] || return 1
    REPO=$(read_git rev-parse --show-toplevel 2>/dev/null)
    [ -n "$REPO" ]
}

branch_name() {
    read_git symbolic-ref --quiet --short HEAD || read_git rev-parse --short HEAD
} 2>/dev/null

# count_changes <repository>: prints the repository, and then "<files> <ahead> <behind>"
count_changes() {
    REPO=$1
    printf '%s\n' "$REPO"
    read_git status --porcelain=v2 --branch | awk '
        $2 == "branch.ab" { ahead = $3 + 0; behind = -$4; next }
        !/^#/ { files++ }
        END { print files + 0, ahead + 0, behind + 0 }'
}

gadget_status() {
    local branch repo="" files="" ahead=0 behind=0 colour=green length
    command -v git >/dev/null 2>&1 && find_repo || return
    branch=$(branch_name)
    [ -z "$branch" ] && return
    length=$(setting length)
    [ "${#branch}" -gt "$length" ] && branch="${branch:0:$length}…"
    # Counting takes a while in a large repository
    { IFS= read -r repo; read -r files ahead behind; } < <(cached 5 count_changes "$REPO")
    # Still the ones of the repository that you were in before
    [ "$repo" = "$REPO" ] || files="" ahead=0 behind=0
    branch=$(plain "$branch")
    [ "${files:-0}" -gt 0 ] && branch+=" ±$files" colour=yellow
    [ "${ahead:-0}" -gt 0 ] && branch+=" ↑$ahead"
    [ "${behind:-0}" -gt 0 ] && branch+=" ↓$behind"
    paint "$colour" "$branch"
}
