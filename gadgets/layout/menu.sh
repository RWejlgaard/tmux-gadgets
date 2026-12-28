LIST_ENTER="use it"
LIST_EMPTY="This desktop doesn't say which layout it uses."

items() {
    local state number name
    while read -r state number name; do
        printf '%s\t%s\t%s\n' "$number" "$([ "$state" = current ] && echo 2)" "$name"
    done < <(list_layouts)
}

on_choose() {
    if [ -n "$(kde_keyboard getLayoutsList)" ]; then kde_keyboard setLayout "$1" >/dev/null
    elif [ -n "$SWAYSOCK" ]; then act "Switching..." swaymsg input type:keyboard xkb_switch_layout "$1"
    else NOTICE="Switch it in your desktop, this one can't be asked to."; fi
}

list_menu
