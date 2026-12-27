# Prints a link and waits until it's used

printf '\n'
"$TAILSCALE" up && exit
[ "$OS" = Linux ] && . "$GADGET_DIR/terminal.sh" up
