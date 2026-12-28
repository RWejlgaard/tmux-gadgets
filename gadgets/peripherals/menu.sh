LIST_ENTER=""
LIST_EMPTY="No devices with a battery are connected."

items() {
    local percent kind name colour
    while IFS=$'\t' read -r percent kind name; do
        case "$(level "$percent")" in red) colour=1 ;; yellow) colour=3 ;; *) colour=2 ;; esac
        printf '%s\t%s\t%-30s %-12s %3d%%\n' "$name $kind" "$colour" "${name:0:30}" "$kind" "$percent"
    done < <(list_devices)
}

list_menu
