. "$ROOT/lib/fun.sh"

NAME="Top command"
LABEL="TODAY:"
CATEGORY="Fun"
ABOUT="The command you type the most, from the history of your shell. Only the name of the command, and for some what comes right after it, like git status."
MENU="The top ten, and what that says about you"
MENU_SIZE=56x18
NEEDS="fish, or bash or zsh with times in its history"

# Prints "<time> <tab> <command>" for each line in the histories that has a time
read_history() {
    # - cmd: git status
    #   when: 1766000000
    awk '/^- cmd: / { command = substr($0, 8) } /^  when: / { print $2 "\t" command }' \
        "${XDG_DATA_HOME:-$HOME/.local/share}/fish/fish_history" 2>/dev/null
    # #1766000000 and then the command
    awk '/^#[0-9]+$/ { time = substr($0, 2); next } time { print time "\t" $0; time = "" }' "${HISTFILE:-$HOME/.bash_history}" 2>/dev/null
    # : 1766000000:0;git status
    awk -F ';' '/^: [0-9]+:[0-9]+;/ { split($1, part, ":"); sub(/^[^;]*;/, ""); print part[2] + 0 "\t" $0 }' "${ZDOTDIR:-$HOME}/.zsh_history" "$HOME/.zhistory" 2>/dev/null
}

# Prints "<times> <command>" for today, the most first
count_commands() {
    read_history | LC_ALL=C awk -F '\t' -v midnight="$(epoch "$(date +%Y-%m-%d)")" '
        $1 >= midnight {
            n = split($2, word, " "); i = 1
            # What goes before a command, like LANG=C sudo
            while (i < n && (word[i] ~ /^[A-Za-z_]+=/ || word[i] ~ /^(sudo|doas|time|command|env)$/)) i++
            name = word[i]; sub(/.*\//, "", name)
            # Nothing that could be private, so only letters
            if (name !~ /^[A-Za-z0-9._+-]+$/) next
            if (name ~ /^(git|cargo|npm|docker|podman|kubectl|systemctl|gh|go|make|tmux|brew|apt|dnf|emerge|pacman)$/ && word[i + 1] ~ /^[a-z][a-z-]*$/) name = name " " word[i + 1]
            count[name]++
        }
        END { for (name in count) print count[name], name }' | sort -k 1,1nr -k 2 | head -n 10
}

gadget_status() {
    local times="" name=""
    read -r times name < <(cached 120 count_commands)
    [ -n "$name" ] && plain "$name x$times"
}
