FOOTER="space pause   n next   p previous   ←→ 10 seconds   q close"

draw() {
    local state="" title="" artist=""
    { IFS= read -r state; IFS= read -r title; IFS= read -r artist; } < <(now_playing)
    title=${title//[[:cntrl:]]/} artist=${artist//[[:cntrl:]]/}
    if [ -z "$title" ]; then
        printf '\n  Nothing is playing.\n'
        return
    fi
    printf '\n  %s%s%s\n  %s\n\n  %s%s%s\n' "$BOLD" "${title:0:$((COLS - 4))}" "$RESET" "${artist:0:$((COLS - 4))}" "$DIM" "$state" "$RESET"
}

# control <play-pause|next|previous|back|forward>
control() {
    local app
    if [ "$OS" != "Darwin" ]; then
        case "$1" in
            back) playerctl position 10- ;;
            forward) playerctl position 10+ ;;
            *) playerctl "$1" ;;
        esac
    elif app=$(mac_player); then
        case "$1" in
            play-pause) osascript -e "tell application \"$app\" to playpause" ;;
            next|previous) osascript -e "tell application \"$app\" to $1 track" ;;
            back) osascript -e "tell application \"$app\" to set player position to (player position - 10)" ;;
            forward) osascript -e "tell application \"$app\" to set player position to (player position + 10)" ;;
        esac
    else
        case "$1" in play-pause) nowplaying-cli togglePlayPause ;; next|previous) nowplaying-cli "$1" ;; esac
    fi >/dev/null 2>&1
    # It takes a moment until the player says something else
    sleep 0.2
}

on_key() {
    case "$1" in
        Space|Enter) control play-pause ;;
        n) control next ;;
        p) control previous ;;
        Left|h) control back ;;
        Right|l) control forward ;;
    esac
}

REFRESH=1
ui_loop
