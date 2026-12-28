draw() {
    local prefix
    prefix=$(tmux show-options -gv prefix)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    case "$(nesting)" in
        inner)
            printf '  This is the inner one. The outer one gets your keys first.\n\n'
            printf '  If its prefix is %s as well, press that twice for this one.\n' "$prefix"
            ;;
        outer)
            printf '  There is another tmux in this pane. This one gets your keys\n  first.\n\n'
            printf '  Press %s twice for the one inside, if that is its prefix too.\n' "$prefix"
            ;;
        *) printf '  This is the only tmux.\n' ;;
    esac
}

ui_loop
