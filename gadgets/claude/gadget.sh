NAME="Claude Code"
LABEL="CLAUDE:"
CATEGORY="Development"
ABOUT="Your Claude Code sessions: how many wait for an answer, are busy, or are done."
MENU="Go to a session"
MENU_SIZE=76x18
NEEDS="Claude Code"

# The installer puts it where tmux may not look
CLAUDE=$(command -v claude || echo "$HOME/.local/bin/claude")

# Prints "<waiting|busy|idle> <tab> <pid> <tab> <id> <tab> <folder> <tab> <name>" for
# each session. Only the ones in the background have an id, for others it's -.
list_sessions() {
    local output
    output=$("$CLAUDE" agents --json </dev/null) || return 1
    printf '%s\n' "$output" | awk '
        /^  \{/ { split("", v) }
        /^    "[A-Za-z]+": / {
            key = $1; gsub(/[":]/, "", key)
            value = $0; sub(/^ *"[A-Za-z]+": /, "", value); sub(/,$/, "", value)
            if (value ~ /^"/) {
                value = substr(value, 2, length(value) - 2)
                gsub(/\\[ntr]/, " ", value); gsub(/\\"/, "\"", value)
            }
            v[key] = value
        }
        /^  \}/ && v["pid"] != "" {
            state = "idle"
            if (v["status"] == "busy" || (v["status"] == "" && v["state"] == "working")) state = "busy"
            if (v["status"] == "waiting" || v["state"] == "blocked") state = "waiting"
            printf "%s\t%s\t%s\t%s\t%s\n", state, v["pid"], (v["id"] == "" ? "-" : v["id"]), v["cwd"], v["name"]
        }'
}

gadget_status() {
    local waiting busy idle
    [ -x "$CLAUDE" ] || return
    read -r waiting busy idle < <(cached 5 list_sessions | awk -F'\t' '
        { n[$1]++ } END { print n["waiting"] + 0, n["busy"] + 0, n["idle"] + 0 }')
    if [ "$waiting" -gt 0 ]; then
        paint yellow "$waiting WAITING"
    elif [ "$busy" -gt 0 ]; then
        paint green "$busy busy"
    elif [ "$idle" -gt 0 ]; then
        paint green "$idle idle"
    fi
}
