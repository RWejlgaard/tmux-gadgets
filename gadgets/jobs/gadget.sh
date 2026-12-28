. "$ROOT/lib/system.sh"

NAME="Jobs"
LABEL="JOBS:"
CATEGORY="Tmux"
ABOUT="Commands in other panes that take long, and the ones that finished until you've seen them."
MENU="How long each one takes, and go there"
MENU_SIZE=76x20
SETTINGS=(
    "after|Commands that take longer than (seconds)|number|60"
    "ignore|Not these|text|vim nvim vi nano emacs hx less man ssh mosh-client tmux top htop btop claude codex gemini aider node watch journalctl lazygit k9s psql mysql python python3"
    "notify|Tell when one finishes|on,off|off"
)

# Keeps "<pane>.<process of its shell> <command> <started> <finished> <exit status>" for
# each pane where something runs or has finished. Prints the ones that take long enough.
#
# The exit status is there if your shell sets it, see the README.
update_jobs() {
    local file
    file=$(state_file)
    {
        cat "$file" 2>/dev/null
        echo ---
        tmux list-panes -a -F '#{pane_id}.#{pane_pid} #{pane_current_command} #{&&:#{&&:#{pane_active},#{window_active}},#{session_attached}} #{?#{@gadgets-exit},#{@gadgets-exit},-}' 2>/dev/null
    } | awk -v now="$(date +%s)" -v after="$(setting after)" -v ignore="$(setting ignore)" '
        BEGIN {
            n = split(ignore, list, " "); for (i = 1; i <= n; i++) ignored[list[i]] = 1
            n = split("sh bash zsh fish dash ksh tcsh csh nu elvish xonsh ash", list, " "); for (i = 1; i <= n; i++) shell[list[i]] = 1
        }
        /^---$/ { listed = 1; next }
        !listed { command[$1] = $2; started[$1] = $3; finished[$1] = $4; status[$1] = $5; next }
        {
            sub(/^-/, "", $2)
            if ($2 in shell) {
                if (!($1 in command)) next
                if (finished[$1] == "-") {
                    # It stopped after we looked the last time
                    if (now - started[$1] < after) next
                    finished[$1] = now; status[$1] = $4
                }
                # Looking at the pane is enough to know
                if ($3 == 1) next
            } else {
                if ($2 in ignored) next
                if (command[$1] != $2 || finished[$1] != "-") { command[$1] = $2; started[$1] = now; finished[$1] = "-"; status[$1] = "-" }
            }
            print $1, command[$1], started[$1], finished[$1], status[$1]
        }' | save_state
    awk -v now="$(date +%s)" -v after="$(setting after)" '$4 != "-" || now - $3 >= after' "$file"
}

gadget_status() {
    local before after running done_count failed out="" name
    before=$(awk '$4 != "-" { print $1 }' "$(state_file)" 2>/dev/null)
    after=$(update_jobs)
    read -r running done_count failed < <(printf '%s\n' "$after" | awk '
        NF && $4 == "-" { running++ }
        NF && $4 != "-" { if ($5 ~ /^[1-9]/) failed++; else finished++ }
        END { print running + 0, finished + 0, failed + 0 }')
    if [ "$(setting notify)" = on ] && [ -z "$NO_RECORD" ]; then
        printf '%s\n' "$after" | awk '$4 != "-" { print $1, $2 }' | while read -r id name; do
            case $'\n'"$before"$'\n' in *$'\n'"$id"$'\n'*) ;; *) notify "$name finished" ;; esac
        done
    fi
    [ "$failed" -gt 0 ] && out=$(paint red "$failed failed")
    [ "$done_count" -gt 0 ] && out+="${out:+ }$(paint green "$done_count done")"
    [ "$running" -gt 0 ] && out+="${out:+ }$running running"
    [ -n "$out" ] && printf '%s\n' "$out"
}
