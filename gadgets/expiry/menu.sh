LIST_ENTER=""
FOOTER="r check again   q close"
LIST_EMPTY="Fill in what to watch in the settings of this gadget."
[ -n "$(setting sites)$(setting domains)" ] && LIST_CHECK=check_expiry

items() {
    local days kind name colour text
    while read -r days kind name; do
        if [ "$days" = - ]; then
            colour=8 text="unknown"
        else
            case "$(level "$days")" in red) colour=1 ;; yellow) colour=3 ;; *) colour=2 ;; esac
            text="$days days"
        fi
        printf '%s %s\t%s\t%-8s %-34s %s\n' "$kind" "$name" "$colour" "$kind" "$name" "$text"
    done < <(list_expiry)
}

on_item() {
    [ "$1" = r ] && recheck 21600 check_expiry "$(setting sites)" "$(setting domains)"
}

list_menu
