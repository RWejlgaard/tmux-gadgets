BAR_X=14
BAR_WIDTH=36
FIRST_ROW=4
selected=0
notice=""

# set_level <id> <percentage>
set_level() {
    local kind=${1%%:*} name=${1#*:} percent=$2 max value
    # A black screen is hard to undo
    [ "$kind" != leds ] && [ "$percent" -lt 1 ] && percent=1
    [ "$percent" -lt 0 ] && percent=0
    [ "$percent" -gt 100 ] && percent=100
    case "$kind" in
        macos) brightness "$(awk -v p="$percent" 'BEGIN { printf "%.2f", p / 100 }')" ;;
        ddc) ddcutil setvcp 10 $((percent * name / 100)) && recheck_ddc ;;
        *)
            read -r max < "/sys/class/$kind/$name/max_brightness"
            value=$(((percent * max + 50) / 100))
            # Rounding could still turn it off
            [ "$kind" = backlight ] && [ "$value" -lt 1 ] && value=1
            set_sysfs "$kind" "$name" "$value"
            ;;
    esac 2>&1 | tail -n 1
}

recheck_ddc() {
    CACHE_WAIT=1 recheck 300 read_ddc
}

# Only root can write to the file, but logind lets the user who is logged in do it
set_sysfs() {
    local file="/sys/class/$1/$2/brightness"
    if [ -w "$file" ]; then
        echo "$3" > "$file"
    elif command -v busctl >/dev/null 2>&1; then
        busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
            org.freedesktop.login1.Session SetBrightness ssu "$1" "$2" "$3"
    elif command -v brightnessctl >/dev/null 2>&1; then
        brightnessctl --quiet --class="$1" --device="$2" set "$3"
    elif command -v dbus-send >/dev/null 2>&1; then
        dbus-send --system --print-reply=literal --dest=org.freedesktop.login1 \
            /org/freedesktop/login1/session/auto org.freedesktop.login1.Session.SetBrightness \
            "string:$1" "string:$2" "uint32:$3" >/dev/null
    else
        echo "Install brightnessctl to change it."
    fi
}

# Prints on or off, or nothing if there is no night light to turn on
night_light() {
    local state
    if [ "$OS" = "Darwin" ]; then
        command -v nightlight >/dev/null 2>&1 || return
        case "$(nightlight status 2>/dev/null)" in on*) echo on ;; *) echo off ;; esac
        return
    fi
    if command -v busctl >/dev/null 2>&1; then
        state=$(busctl --user get-property org.kde.KWin /org/kde/KWin/NightLight \
            org.kde.KWin.NightLight enabled inhibited 2>/dev/null | tr '\n' ' ')
        case "$state" in
            'b true b false '*) echo on; return ;;
            'b true b true '*) echo off; return ;;
        esac
    fi
    case "$XDG_CURRENT_DESKTOP" in *GNOME*) ;; *) return ;; esac
    case "$(gsettings get org.gnome.settings-daemon.plugins.color night-light-enabled 2>/dev/null)" in
        true) echo on ;;
        false) echo off ;;
    esac
}

toggle_night_light() {
    if [ "$OS" = "Darwin" ]; then
        nightlight toggle
    elif [[ "$XDG_CURRENT_DESKTOP" = *GNOME* ]]; then
        [ "$1" = on ] && set -- false || set -- true
        gsettings set org.gnome.settings-daemon.plugins.color night-light-enabled "$1"
    else
        busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component \
            invokeShortcut s "Toggle Night Color"
    fi >/dev/null 2>&1
}

load() {
    local id percent name
    IDS=() LEVELS=() NAMES=()
    while read -r id percent name; do
        IDS+=("$id") LEVELS+=("$percent") NAMES+=("$name")
    done < <(list_lights)
    [ "$selected" -lt "${#IDS[@]}" ] || selected=0
}

draw() {
    local i j bar filled
    load
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    [ "${#IDS[@]}" -eq 0 ] && printf '  There is nothing to change here.\n'
    for ((i = 0; i < ${#IDS[@]}; i++)); do
        bar="" filled=$(((LEVELS[i] * BAR_WIDTH + 50) / 100))
        for ((j = 0; j < BAR_WIDTH; j++)); do
            [ "$j" -lt "$filled" ] && bar+="█" || bar+="░"
        done
        [ "$i" -eq "$selected" ] && printf '  %s%-10s%s ' "$BOLD" "${NAMES[$i]}" "$RESET" ||
            printf '  %s%-10s%s ' "$DIM" "${NAMES[$i]}" "$RESET"
        printf '%s %3d%%\n\n' "$bar" "${LEVELS[$i]}"
    done
    night=$(night_light)
    [ -n "$night" ] && printf '  Night light  %s%s%s   %sn to change%s\n\n' "$BOLD" "$night" "$RESET" "$DIM" "$RESET"
    [ -n "$notice" ] && printf '  %s\n' "${notice:0:$((COLS - 4))}"
}

# step: how much a key changes. Keyboards often have only a few levels.
step() {
    local id=${IDS[$selected]} max=100
    case "$id" in
        backlight:*|leds:*) read -r max < "/sys/class/${id%%:*}/${id#*:}/max_brightness" ;;
    esac
    [ "$max" -lt 20 ] && echo $(((100 + max - 1) / max)) || echo 5
}

change() {
    [ "${#IDS[@]}" -gt 0 ] && notice=$(set_level "${IDS[$selected]}" "$1")
}

on_key() {
    local level=${LEVELS[$selected]:-0}
    notice=""
    case "$1" in
        Left|h) change $((level - $(step))) ;;
        Right|l) change $((level + $(step))) ;;
        [1-9]) change $(($1 * 10)) ;;
        0) change 100 ;;
        Up|k) [ "$selected" -gt 0 ] && selected=$((selected - 1)) ;;
        Down|j) [ "$selected" -lt $((${#IDS[@]} - 1)) ] && selected=$((selected + 1)) ;;
        n) [ -n "$night" ] && toggle_night_light "$night" ;;
    esac
}

on_click() {
    local i=$((($2 - FIRST_ROW) / 2))
    [ "$2" -ge "$FIRST_ROW" ] && [ "$i" -lt "${#IDS[@]}" ] || return
    selected=$i
    [ "$1" -ge "$BAR_X" ] && [ "$1" -lt $((BAR_X + BAR_WIDTH)) ] &&
        change $((($1 - BAR_X + 1) * 100 / BAR_WIDTH))
}

FOOTER="←→ change   1-9 0 for 10-100%   ↑↓ select   q close"
ui_loop
