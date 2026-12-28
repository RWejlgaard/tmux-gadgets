. "$ROOT/lib/fun.sh"

NAME="Aquarium"
LABEL="FISH:"
CATEGORY="Fun"
ABOUT="One fish for each session. If a session ends, its fish floats for a while."
MENU="Watch them, and switch to a session"
MENU_SIZE=60x20
SETTINGS=(
    "float|A fish floats for (minutes)|number|10"
)

# Prints "<time it ended or -> <attached: 1 or 0> <session>" for each fish. The state has
# the same, which is how it knows what has gone.
list_fish() {
    {
        cat "$(state_file)" 2>/dev/null
        echo ---
        tmux list-sessions -F '#{?session_attached,1,0} #{session_name}' 2>/dev/null
    } | awk -v now="$(date +%s)" -v float="$(setting float)" '
        /^---$/ { listed = 1; next }
        !listed { gone[$1 == "-" ? now : $1] = 1; time = $1; $1 = $2 = ""; sub(/^ +/, ""); was[$0] = time; next }
        { attached = $1; sub(/^[01] /, ""); alive[$0] = 1; print "-", attached, $0 }
        END {
            for (name in was) if (!(name in alive)) {
                time = was[name] == "-" ? now : was[name]
                if (now - time < float * 60) print time, 0, name
            }
        }'
}

gadget_status() {
    local fish time attached _ out="" i=0 body
    fish=$(list_fish)
    [ -n "$fish" ] || return
    [ -n "$NO_RECORD" ] || printf '%s\n' "$fish" | save_state
    while read -r time attached _; do
        i=$((i + 1))
        [ "$i" -gt 12 ] && break
        if [ "$time" != - ]; then body="x_x"
        # They turn around now and then
        elif [ $((($(date +%s) / 20 + i * 7) % 3)) -eq 0 ]; then body="<><"
        else body="><>"; fi
        [ "$attached" = 1 ] && body=$(paint cyan "$body")
        out+="${out:+ $(pick $((i * 5 + $(date +%s) / 10)) ° . o) }$body"
    done <<< "$fish"
    printf '%s\n' "$out"
}
