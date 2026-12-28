. "$ROOT/lib/system.sh"

NAME="GitHub"
LABEL="GITHUB:"
CATEGORY="Development"
ABOUT="Pull requests that wait for your review, and your own ones with a check that failed."
MENU="Open them in the browser"
MENU_SIZE=84x20
NEEDS="gh, signed in with: gh auth login"
SETTINGS=(
    "every|Check every (minutes)|number|5"
)

# Prints "<review|failed> <tab> <url> <tab> <repository> <tab> <title>"
list_pulls() {
    local fields='.[] | [.url, .repository.nameWithOwner, .title] | @tsv' reviews failed
    reviews=$(gh search prs --review-requested=@me --state=open --archived=false --json url,repository,title --jq "$fields") || return 1
    failed=$(gh search prs --author=@me --state=open --archived=false --checks=failure --json url,repository,title --jq "$fields") || return 1
    [ -n "$reviews" ] && printf '%s\n' "$reviews" | sed $'s/^/review\t/'
    [ -n "$failed" ] && printf '%s\n' "$failed" | sed $'s/^/failed\t/'
    return 0
}

pulls() {
    cached $(($(setting every) * 60)) list_pulls
}

gadget_status() {
    local reviews failed out=""
    has gh || return
    read -r reviews failed < <(pulls | awk '{ n[$1]++ } END { print n["review"] + 0, n["failed"] + 0 }')
    if [ "$reviews" -eq 1 ]; then out=$(paint yellow "1 review")
    elif [ "$reviews" -gt 1 ]; then out=$(paint yellow "$reviews reviews"); fi
    [ "$failed" -gt 0 ] && out+="${out:+ }$(paint red "$failed failed")"
    [ -n "$out" ] && printf '%s\n' "$out"
}
