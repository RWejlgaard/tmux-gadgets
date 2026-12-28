. "$ROOT/lib/system.sh"

NAME="Backup"
LABEL="BACKUP:"
CATEGORY="System"
ABOUT="How long ago the last backup was. Hidden while that is recent."
MENU="When it was, and where that comes from"
MENU_SIZE=64x12
NEEDS="Time Machine, restic or borg with their settings in the environment of tmux, or a file that changes with every backup"
SETTINGS=(
    "file|File or folder that every backup changes|text|"
    "warn|Yellow from (days)|number|2"
    "crit|Red from (days)|number|7"
)

# Prints "<time> <what told so>", with the time in seconds since 1970 or - if there
# is no backup
last_backup() {
    local file time=""
    file=$(expand_path "$(setting file)")
    if [ -n "$file" ]; then
        time=$(file_time "$file")
        echo "${time:--} $file"
    elif [ "$OS" = "Darwin" ] && has tmutil && tmutil destinationinfo 2>/dev/null | grep -q '^Name'; then
        # .../2026-12-28-101112.backup
        time=$(tmutil latestbackup 2>/dev/null | sed -nE 's/.*([0-9]{4}-[0-9]{2}-[0-9]{2})-([0-9]{2})([0-9]{2})[0-9]{2}.*/\1 \2:\3/p')
        # It can only look on a drive that is there
        [ -n "$time" ] || return 1
        echo "$(epoch "${time% *}" "${time#* }") Time Machine"
    elif has restic && [ -n "$RESTIC_REPOSITORY$RESTIC_REPOSITORY_FILE" ]; then
        # The times of all snapshots, in the time zone of this computer or near it
        time=$(restic snapshots --no-lock --json </dev/null) || return 1
        time=$(printf '%s\n' "$time" | grep -oE '"time":"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}' | cut -c 9- | sort | tail -n 1)
        [ -n "$time" ] && time=$(epoch "${time%T*}" "${time#*T}")
        echo "${time:--} restic"
    elif has borg && [ -n "$BORG_REPO" ]; then
        time=$(borg list --last 1 --format '{time:%Y-%m-%d %H:%M}{NL}' </dev/null) || return 1
        [ -n "$time" ] && time=$(epoch "${time% *}" "${time#* }")
        echo "${time:--} borg"
    fi
}

gadget_status() {
    local time _ days
    read -r time _ < <(cached 1800 last_backup "$(setting file)")
    [ -z "$time" ] && return
    if [ "$time" = - ]; then
        paint red never
        return
    fi
    days=$((($(date +%s) - time) / 86400))
    [ "$days" -ge "$(setting warn)" ] && paint "$(level "$days")" "$days days ago"
}
