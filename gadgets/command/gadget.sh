. "$ROOT/lib/system.sh"

NAME="Command"
LABEL="CMD:"
CATEGORY="Other"
ABOUT="What a command of your own prints. For a second one, copy the folder of this gadget to ~/.config/tmux-gadgets/gadgets/ under another name."
MENU="All of its output"
MENU_SIZE=84x26
SETTINGS=(
    "command|Command|text|"
    "every|Run every (seconds)|number|30"
    "warn|Yellow from (empty for never)|text|"
    "crit|Red from (empty for never)|text|"
)

# Prints the exit status first
run_command() {
    local output
    output=$(cd && bash -c "$1" 2>&1 </dev/null | head -n 500; exit "${PIPESTATUS[0]}")
    printf '%s\n' "$?" "$output"
}

output() {
    [ -n "$(setting command)" ] && cached "$(setting every)" run_command "$(setting command)"
}

gadget_status() {
    local status="" text="" colour=default
    { IFS= read -r status; IFS= read -r text; } < <(output)
    [ -z "$status" ] && return
    if [ "$status" != 0 ]; then
        colour=red text=${text:-failed}
    elif [[ "$text" =~ ^-?[0-9]+ ]] && [[ "$(setting warn) $(setting crit)" =~ ^-?[0-9]+\ -?[0-9]+$ ]]; then
        [[ "$text" =~ ^-?[0-9]+ ]] && colour=$(level "${BASH_REMATCH[0]}")
    fi
    [ -z "$text" ] && return
    text=$(plain "$text")
    [ "${#text}" -gt 40 ] && text="${text:0:39}…"
    paint "$colour" "$text"
}
