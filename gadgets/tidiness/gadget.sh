. "$ROOT/lib/fun.sh"

NAME="Tidiness"
CATEGORY="Fun"
ABOUT="The lines you've added today against the ones you've deleted. Deleting is better."
MENU="For each repository"
MENU_SIZE=66x16
NEEDS="git"
SETTINGS=(
    "folders|Folders to look in|text|~"
    "depth|How many folders deep|number|3"
)

# Prints "<added> <deleted> <repository>" for each one that you've committed to today
count_changes() {
    local repo email
    find_repos | while IFS= read -r repo; do
        email=$(git -C "$repo" config user.email 2>/dev/null)
        [ -n "$email" ] || continue
        git -C "$repo" log --all --no-merges --fixed-strings --author="<$email>" --since="$(date +%Y-%m-%d) 00:00" --format= --numstat 2>/dev/null </dev/null |
            awk -v name="${repo##*/}" 'NF >= 3 { a += $1; d += $2; n++ } END { if (n) print a + 0, d + 0, name }'
    done
}

changes() {
    cached 600 count_changes "$(setting folders)" "$(setting depth)" "$(date +%m-%d)"
}

lines() {
    echo "$(thousands "$1") $([ "$1" -eq 1 ] && echo line || echo lines)"
}

gadget_status() {
    local added deleted
    has git || return
    read -r added deleted < <(changes | awk '{ a += $1; d += $2 } END { print a + 0, d + 0 }')
    if [ "$added" -gt "$deleted" ]; then echo "MADE: $(lines $((added - deleted)))"
    elif [ "$deleted" -gt 0 ]; then paint green "TIDIED: $(lines $((deleted - added)))"; fi
}
