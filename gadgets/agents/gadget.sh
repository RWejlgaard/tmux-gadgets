. "$ROOT/lib/system.sh"

NAME="Coding agents"
LABEL="AGENTS:"
CATEGORY="Development"
ABOUT="The coding agents in your panes, such as Claude Code, Codex, Gemini and Aider: how many wait for an answer or are busy. It goes by what's on their screen."
MENU="Go to an agent"
MENU_SIZE=76x18
SETTINGS=(
    "names|Programs|text|claude codex gemini aider opencode goose amp cursor-agent copilot crush qwen droid"
)

# Prints "<waiting|busy|idle> <pane> <agent> <window>" for each one
list_agents() {
    local pane name screen state window
    pane_processes | awk -v names="$(setting names)" '
        BEGIN { n = split(names, name, " "); for (i = 1; i <= n; i++) wanted[name[i]] = 1 }
        {
            # The program itself, or what node or python runs
            for (i = 3; i <= 5 && i <= NF; i++) {
                program = $i; sub(/.*\//, "", program); sub(/\.(js|mjs|py|exe)$/, "", program)
                if ((program in wanted) && !seen[$1]++) print $1, program
                if (i == 3 && program !~ /^(node|bun|deno|python[0-9.]*|uv|npx|npm|sh|bash)$/) break
            }
        }' |
    while read -r pane name; do
        # Questions and progress are near the end
        screen=$(tmux capture-pane -p -t "$pane" 2>/dev/null | grep . | tail -n 25)
        state=idle
        if printf '%s\n' "$screen" | grep -qiE '(do you want|would you like) to|❯ *1\. |› *1\. |[[(]y/n|yes, (allow|proceed|and)|allow (this )?(command|once|execution)|approve|enter to (confirm|select|submit)|waiting for (your )?(input|approval|confirmation)'; then
            state=waiting
        elif printf '%s\n' "$screen" | grep -qiE '(esc|ctrl[+-]c) (to |twice to )?(interrupt|cancel|stop)|press esc to|[⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏]'; then
            state=busy
        fi
        window=$(tmux display-message -p -t "$pane" '#{session_name}:#{window_index} #{pane_current_path}')
        echo "$state $pane $name $window"
    done
}

gadget_status() {
    local waiting busy idle
    read -r waiting busy idle < <(cached 5 list_agents "$(setting names)" | awk '
        { n[$1]++ } END { print n["waiting"] + 0, n["busy"] + 0, n["idle"] + 0 }')
    if [ "$waiting" -gt 0 ] && [ "$busy" -gt 0 ]; then
        paint yellow "$waiting waiting $busy busy"
    elif [ "$waiting" -gt 0 ]; then paint yellow "$waiting waiting"
    elif [ "$busy" -gt 0 ]; then paint green "$busy busy"
    elif [ "$idle" -gt 0 ]; then echo "$idle idle"
    fi
}
