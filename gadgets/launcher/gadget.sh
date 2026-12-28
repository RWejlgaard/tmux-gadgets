. "$ROOT/lib/system.sh"

NAME="Launcher"
CATEGORY="Tmux"
ABOUT="A menu of your own commands."
MENU="Run one in a popup, in a window or in the background"
SETTINGS=(
    "text|Text|text|RUN"
)

LAUNCHER_FILE="$CONFIG_DIR/launcher.conf"

# Prints "<number of the line> <tab> <name> <tab> <where> <tab> <command>"
list_commands() {
    awk -F ' *[|] *' '
        /^ *(#|$)/ || NF < 3 { next }
        {
            name = $1; where = $2; command = $0
            sub(/^[^|]*[|][^|]*[|] */, "", command)
            print NR "\t" name "\t" where "\t" command
        }' "$LAUNCHER_FILE" 2>/dev/null
}

gadget_status() {
    plain "$(setting text)"
}
