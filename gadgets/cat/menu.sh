FOOTER="s stroke   t throw something   q close"
says=""

page() {
    local what where
    read -r what where < <(cat_place)
    # shellcheck disable=SC2016 # it's a drawing
    if [ "$what" = zzz ]; then printf '%s\n' '   |\      _,,,---,,_' '   /,`.-´`´    -.  ;-;;,_  z z' '  |,4-  ) )-,_..;\ (  `´-´' ' `---´´(_/--´  `-´\_)'
    else printf '%s\n' '    /\_/\' '   ( o.o )' '    > ^ <' ''; fi
    printf '\n%s\n' "${says:-$([ "$what" = zzz ] && echo "It sleeps on $where." || echo "It's busy with $where.")}"
}

on_key() {
    case "$1" in
        s|Space) says=$(pick "$RANDOM" "Prrrrr." "It lets you, for now." "It bites. Gently." "It moves exactly out of reach.") ;;
        t) says=$(pick "$RANDOM" "It looks at it, and then at you." "It pushes it off the status bar." "It brings back something else.") ;;
        *) says="" ;;
    esac
}

show_page
