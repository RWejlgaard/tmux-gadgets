# Loaded before everything else, including every gadget. Has to work with the
# bash 3.2 that macOS ships.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/tmux-gadgets"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/tmux-gadgets"
OS=$(uname)

# ---- For gadgets --------------------------------------------------------------

# setting <key>: the value of one of the gadget's SETTINGS
setting() {
    local variable="SETTING_$1"
    printf '%s\n' "${!variable}"
}

# paint <colour> <text>: text in a tmux colour, such as red or colour12
paint() {
    printf '%s\n' "#[fg=$1]$2#[fg=default]"
}

# level <value>: green, yellow or red, going by the "warn" and "crit" settings.
# If crit is the lower of the two, low values are the bad ones.
level() {
    local warn crit
    warn=$(setting warn) crit=$(setting crit)
    if [ "$crit" -ge "$warn" ]; then
        if [ "$1" -ge "$crit" ]; then echo red
        elif [ "$1" -ge "$warn" ]; then echo yellow
        else echo green; fi
    else
        if [ "$1" -le "$crit" ]; then echo red
        elif [ "$1" -le "$warn" ]; then echo yellow
        else echo green; fi
    fi
}

# record <number>: adds to the history that graph_menu draws
record() {
    local file="$STATE_DIR/samples/$GADGET" now last
    [ -n "$NO_RECORD" ] && return
    [ -d "$STATE_DIR/samples" ] || mkdir -p "$STATE_DIR/samples" || return
    now=$(date +%s)
    # Every attached client updates the status bar, but one sample is enough
    last=$(tail -n 1 "$file" 2>/dev/null)
    last=${last%% *}
    [ -n "$last" ] && [ $((now - last)) -ge 0 ] && [ $((now - last)) -lt 4 ] && return
    echo "$now $1" >> "$file"
    # A week of samples is about 2 MB
    if [ "$(wc -c < "$file")" -gt 3000000 ]; then
        tail -n 130000 "$file" > "$file.$$" && mv "$file.$$" "$file"
    fi
}

# plain <text>: makes text from elsewhere, like the name of a song or a network,
# safe to show. tmux would run a command in it that is written as #(command).
plain() {
    local text=${1//[[:cntrl:]]/}
    printf '%s\n' "${text//\#/♯}"
}

# open_script <script> <width>x<height> [argument...]
# run_script <script> [argument...]
# The tmux command that runs another script of this gadget, in a menu or in the
# background. For the items of a tmux display-menu in an open.sh.
open_script() {
    local script=$1 size=$2
    shift 2
    echo "run-shell -b \"'$ROOT/scripts/gadget-menu.sh' $GADGET:$script $CLIENT ${MENU_X:--} $size $*\""
}

run_script() {
    local script=$1
    shift
    echo "run-shell -b \"'$ROOT/scripts/run.sh' $GADGET $script $*\""
}

# show_menu <title> <name> <key> <command>...: a tmux menu above the gadget, for an
# open.sh. See display-menu in tmux(1) for the items.
show_menu() {
    local title=$1 flags=-O
    shift
    # The -- is for a first item that is disabled, which starts with a hyphen.
    # A menu that isn't opened directly by a mouse binding ignores the mouse without
    # -M, which tmux before 3.5 doesn't have
    tmux list-commands display-menu | grep -q '\[-[A-Z]*M' && flags=-OM
    tmux display-menu "$flags" -c "$CLIENT" -x "${MENU_X:-C}" -y S -T "${title:+#[align=centre] $title }" -- "$@"
}

# ---- Loading gadgets ----------------------------------------------------------

# Sets GADGET_DIR to the folder of a gadget. Your own gadgets go before the ones
# that come with the plugin.
find_gadget() {
    [[ "$1" =~ ^[a-z0-9-]+$ ]] || return 1
    for GADGET_DIR in "$CONFIG_DIR/gadgets/$1" "$ROOT/gadgets/$1"; do
        [ -f "$GADGET_DIR/gadget.sh" ] && return 0
    done
    return 1
}

# What the loaded gadget shows on the status bar: its label and its gadget_status, or
# nothing if that is empty
status_text() {
    local text label
    text=$(gadget_status)
    text=${text%%$'\n'*}
    [ -z "$text" ] && return
    label=$(plain "$(setting label)")
    printf '%s\n' "${label:+$label }$text"
}

# Loads the gadget.sh of a gadget and its settings. Do this in a subshell to load
# more than one.
load_gadget() {
    local line entry key rest
    find_gadget "$1" || return 1
    GADGET=$1
    NAME=$1 LABEL="" ABOUT="" MENU="" MENU_SIZE=76x26 NEEDS="" SETTINGS=()
    # shellcheck source=/dev/null
    . "$GADGET_DIR/gadget.sh" || return 1
    # Every gadget has this one, see status_text
    SETTINGS=("label|Label (can be empty)|text|$LABEL" ${SETTINGS[@]+"${SETTINGS[@]}"})

    for entry in ${SETTINGS[@]+"${SETTINGS[@]}"}; do
        # key|label|kind|default
        key=${entry%%|*} rest=${entry#*|*|}
        printf -v "SETTING_$key" '%s' "${rest#*|}"
    done
    [ -r "$CONFIG_DIR/settings.conf" ] || return 0
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in "$GADGET."*=*) ;; *) continue ;; esac
        key=${line%%=*} key=${key#*.}
        [[ "$key" =~ ^[a-z0-9_]+$ ]] && printf -v "SETTING_$key" '%s' "${line#*=}"
    done < "$CONFIG_DIR/settings.conf"
    return 0
}

# Sets three arrays with everything on the status bar, in the configured order:
#   GADGETS   names of gadgets, and folders as "[Name" or just "["
#   ENABLED   1 or 0
#   INSIDE    1 for gadgets in the folder that comes before them, otherwise 0
#
# The config has a gadget per line, commented out if it's disabled. The ones between
# [Name] and [/] are in a folder. Gadgets it doesn't mention go last and are off.
load_gadgets() {
    local line name path inside=0 config="$CONFIG_DIR/gadgets.conf" seen=" "
    local gadget_line='^[[:space:]]*(#?)[[:space:]]*([a-z0-9-]+)[[:space:]]*$'
    local folder_line='^[[:space:]]*(#?)[[:space:]]*\[(.*)\][[:space:]]*$'
    GADGETS=() ENABLED=() INSIDE=()
    [ -r "$config" ] || config="$ROOT/gadgets/default.conf"
    while IFS= read -r line || [ -n "$line" ]; do
        if [[ "$line" =~ $folder_line ]]; then
            name=${BASH_REMATCH[2]} line=${BASH_REMATCH[1]}
            inside=0
            [ "$name" = / ] && continue
            add_item "[$name" "$line" 0
            inside=1
        elif [[ "$line" =~ $gadget_line ]]; then
            name=${BASH_REMATCH[2]} line=${BASH_REMATCH[1]}
            case "$seen" in *" $name "*) continue ;; esac
            find_gadget "$name" || continue
            seen+="$name "
            add_item "$name" "$line" "$inside"
        fi
    done < "$config"
    for path in "$CONFIG_DIR"/gadgets/*/gadget.sh "$ROOT"/gadgets/*/gadget.sh; do
        [ -f "$path" ] || continue
        name=${path%/gadget.sh} name=${name##*/}
        case "$seen" in *" $name "*) continue ;; esac
        find_gadget "$name" || continue
        seen+="$name "
        add_item "$name" "#" 0
    done
}

# add_item <name> <"#" if it's off> <inside>, for load_gadgets
add_item() {
    GADGETS+=("$1")
    [ -z "$2" ] && ENABLED+=(1) || ENABLED+=(0)
    INSIDE+=("$3")
}

# What a gadget prints, without the colours
strip_styles() {
    local text=$1
    case "$text" in *'#{'*) text=$(tmux display-message -p "$text") ;; esac
    printf '%s\n' "$text" | sed 's/#\[[^]]*\]//g'
}
