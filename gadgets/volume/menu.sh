LIST_ENTER="use this output"
FOOTER="←→ volume   m mute   q close"
LIST_EMPTY=""

header() {
    local level state bar="" i
    read -r level state < <(volume)
    [ -z "$level" ] && { printf '  There is nothing to play sound with.'; return; }
    for ((i = 0; i < 40; i++)); do
        [ $((i * 100)) -lt $((level * 40)) ] && bar+="█" || bar+="░"
    done
    printf '  %s %3d%%  %s' "$bar" "$level" "$([ "$state" = muted ] && echo muted)"
}

# "<id> <tab> <1 if it's used> <tab> <name>" for each output
list_outputs() {
    local current
    if [ "$OS" = "Darwin" ]; then
        has SwitchAudioSource || return
        current=$(SwitchAudioSource -c -t output)
        SwitchAudioSource -a -t output | awk -v current="$current" '{ print $0 "\t" ($0 == current) "\t" $0 }'
    elif has pactl; then
        current=$(pactl get-default-sink 2>/dev/null)
        LC_ALL=C pactl list sinks 2>/dev/null | awk -v current="$current" '
            $1 == "Name:" { name = $2 }
            $1 == "Description:" { sub(/^[ \t]*Description: /, ""); print name "\t" (name == current) "\t" $0 }'
    elif has wpctl; then
        LC_ALL=C wpctl status 2>/dev/null | awk '
            /Sinks:/ { sinks = 1; next }
            sinks && /(Sources|Sink endpoints|Filters|Streams):/ { exit }
            sinks && match($0, /[0-9]+\. /) {
                id = substr($0, RSTART, RLENGTH - 2); used = /\*/
                name = substr($0, RSTART + RLENGTH); sub(/ *\[vol:.*/, "", name)
                print id "\t" used "\t" name
            }'
    fi
}

items() {
    local id used name
    while IFS=$'\t' read -r id used name; do
        printf '%s\t%s\t%s\n' "$id" "$([ "$used" = 1 ] && echo 2 || echo 8)" "$name"
    done < <(list_outputs)
}

on_choose() {
    if [ "$OS" = "Darwin" ]; then act "Changing..." SwitchAudioSource -t output -s "$1"
    elif has pactl; then act "Changing..." pactl set-default-sink "$1"
    else act "Changing..." wpctl set-default "$1"
    fi
}

# change <+5|-5|mute>
change() {
    local level state
    read -r level state < <(volume)
    [ -z "$level" ] && return
    # Louder than 100% sounds bad
    level=$((level + ${1/mute/0}))
    [ "$level" -gt 100 ] && level=100
    [ "$level" -lt 0 ] && level=0
    if [ "$OS" = "Darwin" ]; then
        if [ "$1" = mute ]; then
            osascript -e "set volume output muted $([ "$state" = muted ] && echo false || echo true)"
        else
            osascript -e "set volume output volume $level"
        fi
    elif has wpctl; then
        [ "$1" = mute ] && wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle || wpctl set-volume @DEFAULT_AUDIO_SINK@ "$level%"
    elif has pactl; then
        [ "$1" = mute ] && pactl set-sink-mute @DEFAULT_SINK@ toggle || pactl set-sink-volume @DEFAULT_SINK@ "$level%"
    else
        [ "$1" = mute ] && amixer -q set Master toggle || amixer -q set Master "$level%"
    fi >/dev/null 2>&1
}

on_item() {
    case "$1" in
        Left|h) change -5 ;;
        Right|l) change +5 ;;
        m|Space) change mute ;;
    esac
}

list_menu
