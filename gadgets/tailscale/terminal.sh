# Runs tailscale with these arguments as root, because on Linux it only listens to
# root and to the user that is set as its operator

printf '\n  Tailscale only lets root change this.\n\n'
printf '  %sEnter%s  Use sudo this time\n' "$BOLD" "$RESET"
printf '  %sa%s      Use sudo now, and always allow %s to change it\n' "$BOLD" "$RESET" "$USER"
printf '  %sq%s      Cancel\n\n' "$BOLD" "$RESET"
IFS= read -rsn1 answer || exit
case "$answer" in
    "") sudo "$TAILSCALE" "$@" && exit ;;
    a) sudo "$TAILSCALE" set "--operator=$USER" && "$TAILSCALE" "$@" && exit ;;
    *) exit ;;
esac
printf '\n  Press any key to close.'
IFS= read -rsn1 _
