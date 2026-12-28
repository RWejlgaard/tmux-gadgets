# Opens the list of commands in an editor, for <client>

if [ ! -f "$LAUNCHER_FILE" ]; then
    mkdir -p "$CONFIG_DIR"
    cat > "$LAUNCHER_FILE" <<'EXAMPLE'
# Commands for the launcher, each on a line: name | where | command
# Where it runs is one of popup, window and background.

Disk usage | popup | df -h
Processes  | window | top
EXAMPLE
fi
# shellcheck disable=SC2016 # it's for the other shell
tmux new-window -t "$(tmux display-message -c "$1" -p '#{session_id}'):" -n launcher.conf \
    sh -c 'exec ${VISUAL:-${EDITOR:-vi}} "$1"' sh "$LAUNCHER_FILE"
