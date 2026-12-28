. "$ROOT/lib/system.sh"

NAME="Media"
CATEGORY="Media"
ABOUT="The song or video that is playing."
MENU="Pause, skip, and go back or forward"
MENU_SIZE=70x12
NEEDS="playerctl on Linux. On macOS it knows Spotify and Music, and everything with nowplaying-cli"
SETTINGS=(
    "length|Longest text|number|40"
    "paused|Show while paused|on,off|on"
)

# On macOS, which of these players is open. Asking one that isn't would start it.
mac_player() {
    local app
    for app in Spotify Music; do
        pgrep -x "$app" >/dev/null && { echo "$app"; return; }
    done
    return 1
}

# Prints "<Playing|Paused>", the title and the artist, each on a line
now_playing() {
    local app
    if [ "$OS" = "Darwin" ]; then
        if app=$(mac_player); then
            osascript -e "tell application \"$app\"" \
                -e 'if player state is stopped then return ""' \
                -e 'set what to "Paused"' \
                -e 'if player state is playing then set what to "Playing"' \
                -e 'return what & linefeed & (name of current track) & linefeed & (artist of current track)' \
                -e 'end tell' 2>/dev/null
        elif has nowplaying-cli; then
            nowplaying-cli get playbackRate title artist 2>/dev/null | awk '
                NR == 1 { if ($1 == "null") exit; print ($1 > 0 ? "Playing" : "Paused"); next }
                { print ($0 == "null" ? "" : $0) }'
        fi
    elif has playerctl; then
        playerctl metadata --format "{{status}}"$'\n'"{{title}}"$'\n'"{{artist}}" 2>/dev/null
    fi
}

gadget_status() {
    local state="" title="" artist="" text length
    { IFS= read -r state; IFS= read -r title; IFS= read -r artist; } < <(now_playing)
    [ -z "$title" ] && return
    [ "$state" = Playing ] || [ "$(setting paused)" = on ] || return
    text="$title${artist:+ - $artist}"
    length=$(setting length)
    [ "${#text}" -gt "$length" ] && text="${text:0:$((length - 1))}…"
    text=$(plain "$text")
    [ "$state" = Playing ] && echo "▶ $text" || echo "‖ $text"
}
