FOOTER="t send one   q close"

page() {
    local time name any=""
    printf '%s\n' '                       (  ) (@@)  ( )' '                  ____    ________' '   [####]=[####]=|    |==|  ()  ||_o' '    o  o   o  o   o  o    (_)(_)(_)\'
    printf '%s\n\n' '  ==================================='
    while read -r time name; do
        any=1
        printf '%-26s %s ago\n' "$name" "$(duration $(($(date +%s) - time)))"
    done 2>/dev/null < <(head -n 5 "$(state_file arrivals)" 2>/dev/null)
    [ -n "$any" ] || echo "No arrivals yet."
}

on_key() {
    [ "$1" = t ] && echo "$(date +%s) (special service)" | arrive
}

show_page
