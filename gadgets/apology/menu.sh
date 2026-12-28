FOOTER="f forgive   q close"

page() {
    local time="" what=""
    read -r time what < <(regret)
    [ -n "$time" ] || { echo "I have nothing to be sorry about."; return; }
    printf 'Dear %s,\n\n' "$(id -un)"
    printf 'At %s %s. That was not how I wanted this to go.\n\n' "$(clock_of "$time")" "${what//[[:cntrl:]]/}" | fold -s -w 56
    printf '%s\n\nYours, %s\n' "$(pick "$time" "It won't happen again until it does." "I have put some extra zeros aside for you." "You work too hard, and so do I.")" "$(uname -n | cut -d . -f 1)"
}

on_key() {
    [ "$1" = f ] && date +%s | save_state
}

show_page
