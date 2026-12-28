page() {
    local times name first="" most="" bar
    while read -r times name; do
        [ -n "$most" ] || most=$times first=$name
        printf -v bar '%*s' $((times * 20 / most + 1)) ""
        printf '%-20s %5s  %s\n' "${name:0:20}" "$times" "$(coloured 4 "${bar// /█}")"
    done < <(cached 120 count_commands)
    [ -n "$first" ] || { checking count_commands && echo "Checking..." || echo "Nothing yet today."; return; }
    echo
    case "$first" in
        "git status") echo "It hasn't changed since the last time you looked." ;;
        git*) echo "Your history is under control. Some of it." ;;
        ls|ll|l|eza|exa) echo "They're still the same files." ;;
        cd|z) echo "You're looking for something. Or for yourself." ;;
        clear) echo "A tidy screen, a tidy mind." ;;
        vi|vim|nvim|hx|nano|emacs) echo "At least you got out again." ;;
        claude|codex|gemini|aider) echo "You two talk a lot." ;;
        ssh) echo "You're never really here, are you?" ;;
        rm) echo "Is everything all right?" ;;
        *) echo "That could be an alias." ;;
    esac
}

show_page
