#!/usr/bin/env bash

# Works out versions from conventional commits. Pull requests are squashed, so the
# title of each one is a commit on main.
#   release.sh check-title <title>   fail if it isn't a conventional commit
#   release.sh next                  print the next version, or nothing if no commit
#                                    since the last release asks for one

# Types that make a release, and the ones that don't
MAJOR="major"
MINOR="feat"
PATCH="fix|perf|revert"
OTHER="build|chore|ci|docs|refactor|style|test"
TITLE="^($MAJOR|$MINOR|$PATCH|$OTHER)(\([a-z0-9._/-]+\))?(!)?: [^ ].*$"

# bump <title> <body>: prints 3 for major, 2 for minor, 1 for patch, otherwise 0
bump() {
    [[ "$1" =~ $TITLE ]] || { echo 0; return; }
    local type=${BASH_REMATCH[1]} breaking=${BASH_REMATCH[3]}
    local footer=$'(^|\n)BREAKING[ -]CHANGE: '
    if [ -n "$breaking" ] || [[ "$type" =~ ^($MAJOR)$ ]] || [[ "$2" =~ $footer ]]; then echo 3
    elif [[ "$type" =~ ^($MINOR)$ ]]; then echo 2
    elif [[ "$type" =~ ^($PATCH)$ ]]; then echo 1
    else echo 0
    fi
}

check_title() {
    [[ "$1" =~ $TITLE ]] && return
    cat >&2 <<MESSAGE
The title has to be a conventional commit, because it decides the next version:

  major: ...   breaks something for users, 1.2.3 becomes 2.0.0
  feat: ...    adds something, 1.2.3 becomes 1.3.0
  fix: ...     fixes something, 1.2.3 becomes 1.2.4 (also perf and revert)
  docs: ...    no release (also ${OTHER//|/, })

A scope is optional, like "fix(battery): ...". An exclamation mark before the colon,
like "feat!: ...", also makes it a major version.
MESSAGE
    return 1
}

next_version() {
    local last commit highest=0 level major minor patch
    # Only full versions count, the highest one that this commit builds on
    last=$(git tag --merged HEAD --list 'v[0-9]*' --sort=-v:refname | grep -E -m1 '^v[0-9]+\.[0-9]+\.[0-9]+$')
    for commit in $(git rev-list "${last:+$last..}HEAD"); do
        level=$(bump "$(git show -s --format=%s "$commit")" "$(git show -s --format=%b "$commit")")
        [ "$level" -gt "$highest" ] && highest=$level
    done

    IFS=. read -r major minor patch <<< "${last#v}"
    major=${major:-0} minor=${minor:-0} patch=${patch:-0}
    case "$highest" in
        3) echo "v$((major + 1)).0.0" ;;
        2) echo "v$major.$((minor + 1)).0" ;;
        1) echo "v$major.$minor.$((patch + 1))" ;;
    esac
}

case "$1" in
    check-title) check_title "$2" ;;
    next) next_version ;;
    *) sed -n '3,8s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 1 ;;
esac
