LIST_ENTER=""
LIST_EMPTY="Nothing uses your microphone or camera."
has pactl && FOOTER="m mute the microphone   q close"

header() {
    case "$(LC_ALL=C pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null)" in
        *yes) printf '  The microphone is muted.' ;;
        *no) printf '  The microphone is on.' ;;
    esac
}

items() {
    local what name
    while read -r what name; do
        [ "$what" = MIC ] && what="Microphone" || what="Camera"
        printf '%s\t1\t%-12s %s\n' "$what $name" "$what" "$name"
    done < <(list_listeners | sort -u)
}

on_item() {
    [ "$1" = m ] && act "Changing..." pactl set-source-mute @DEFAULT_SOURCE@ toggle
}

list_menu
