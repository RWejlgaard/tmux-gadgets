FOOTER="r run again   q close"

draw() {
    local status="" line
    printf '\n  %s%s%s\n\n' "$BOLD" "$(setting command)" "$RESET"
    if [ -z "$(setting command)" ]; then
        printf '  Fill in a command in the settings of this gadget.\n'
        return
    fi
    checking run_command && printf '  %sRunning...%s\n\n' "$DIM" "$RESET"
    {
        IFS= read -r status
        while IFS= read -r line; do
            line=${line//$'\t'/    }
            line=${line//[[:cntrl:]]/}
            printf '  %s\n' "${line:0:$((COLS - 4))}"
        done
    } < <(output)
    [ "${status:-0}" = 0 ] || printf '\n  %s[31mIt failed with exit status %s%s\n' "$ESC" "$status" "$RESET"
}

on_key() {
    [ "$1" = r ] && [ -n "$(setting command)" ] && recheck "$(setting every)" run_command "$(setting command)"
}

ui_loop
