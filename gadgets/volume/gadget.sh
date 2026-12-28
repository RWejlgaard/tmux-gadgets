. "$ROOT/lib/system.sh"

NAME="Volume"
LABEL="VOL:"
CATEGORY="Media"
ABOUT="How loud the sound is, or whether it's muted."
MENU="Change it, and choose where the sound goes"
MENU_SIZE=70x18
NEEDS="pactl or wpctl on Linux. To choose the output on macOS: switchaudio-osx"

# Prints "<percentage> <on|muted>"
volume() {
    if [ "$OS" = "Darwin" ]; then
        osascript -e 'set s to get volume settings' -e 'return "" & (output volume of s) & " " & (output muted of s)' 2>/dev/null |
            awk '$1 ~ /^[0-9]+$/ { print $1, ($2 == "true" ? "muted" : "on") }'
    elif has wpctl; then
        LC_ALL=C wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null |
            awk '$1 == "Volume:" { printf "%.0f %s\n", $2 * 100, (/MUTED/ ? "muted" : "on") }'
    elif has pactl; then
        { LC_ALL=C pactl get-sink-volume @DEFAULT_SINK@; LC_ALL=C pactl get-sink-mute @DEFAULT_SINK@; } 2>/dev/null | awk '
            /^Volume:/ && match($0, /[0-9]+%/) { level = substr($0, RSTART, RLENGTH - 1) }
            /^Mute:/ { muted = $2 == "yes" }
            END { if (level != "") print level, (muted ? "muted" : "on") }'
    elif has amixer; then
        LC_ALL=C amixer get Master 2>/dev/null | awk '
            match($0, /\[[0-9]+%\]/) { level = substr($0, RSTART + 1, RLENGTH - 3); muted = /\[off\]/ }
            END { if (level != "") print level, (muted ? "muted" : "on") }'
    fi
}

gadget_status() {
    local level state
    read -r level state < <(volume)
    [ -z "$level" ] && return
    [ "$state" = muted ] && paint yellow muted || echo "$level%"
}
