LIST_ENTER=""
FOOTER="u install all   r check again   q close"
LIST_EMPTY=""

header() {
    if checking list_updates; then
        printf '  %sChecking...%s' "$DIM" "$RESET"
    elif needs_reboot; then
        printf '  %s[31mReboot to use the new kernel.%s' "$ESC" "$RESET"
    fi
}

items() {
    local manager name version before=""
    checking list_updates || [ -n "$(updates)" ] || printf '\t\tEverything is up to date.\n'
    while read -r manager name version; do
        [ "$manager" = "$before" ] || printf '\t\t%s\n' "$manager"
        before=$manager
        printf '%s\t\t%-46s %s\n' "$manager/$name" "${name:0:46}" "$version"
    done < <(updates)
}

on_item() {
    case "$1" in
        u) in_window_wait Updates "$ROOT/scripts/run.sh" "$GADGET" install ;;
        r) recheck $(($(setting every) * 3600)) list_updates "$(packages_stamp)" ;;
    esac
}

list_menu
