FOOTER="Enter copy   n another one   q close"

page() {
    printf '"%s"\n\n%s\n' "$(this_excuse)" "$message"
}

on_key() {
    local hour before="" extra=0
    message=""
    case "$1" in
        Enter)
            this_excuse | tr -d '\n' | tmux load-buffer -w -
            message="Copied. Good luck."
            ;;
        n|Space)
            hour=$(date +%Y-%m-%d-%H)
            { read -r before extra < "$(state_file)"; } 2>/dev/null
            [ "$before" = "$hour" ] || extra=0
            echo "$hour $((extra + 1))" | save_state
            ;;
    esac
}

message=""
show_page
