# Runs tailscale in the background: <client> <column> <argument...>. Opens
# terminal.sh if that takes a password.

client=$1 column=$2
shift 2
if ! output=$("$TAILSCALE" "$@" 2>&1 </dev/null); then
    case "$output" in
        *"ccess denied"*|*sudo*)
            "$ROOT/scripts/gadget-menu.sh" "$GADGET:terminal" "$client" "$column" 76x16 "$@"
            ;;
        *) tmux display-message -c "$client" -d 5000 "Tailscale: $(plain "$output")" ;;
    esac
fi
tmux refresh-client -t "$client" -S
