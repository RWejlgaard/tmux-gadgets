FOOTER="f feed   q close"

page() {
    local face says meals=0
    IFS=$'\t' read -r face _ says < <(mood)
    { read -r _ meals < "$(state_file)"; } 2>/dev/null
    printf '   /\\_/\\ \n  %s\n   > ^ <\n\n%s\n\n' "$face" "$says"
    printf '%sProcessor %s%%   Memory %s%%   Meals %s%s\n' "$DIM" "$(value_of cpu)" "$(value_of mem)" "${meals:-0}" "$RESET"
}

on_key() {
    local meals=0
    case "$1" in
        f|Space|Enter)
            { read -r _ meals < "$(state_file)"; } 2>/dev/null
            echo "$(date +%s) $((${meals:-0} + 1))" | save_state
            ;;
    esac
}

show_page
