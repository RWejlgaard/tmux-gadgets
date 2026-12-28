NAME="Brightness"
LABEL="BRI:"
CATEGORY="Hardware"
ABOUT="Brightness of the screen."
MENU="Change it, also of the keyboard, and turn the night light on or off"
MENU_SIZE=60x14
NEEDS="Nothing for a laptop with Linux, ddcutil for other screens, and brightness from Homebrew on macOS"

# Prints a line for each thing with a brightness: "<id> <percentage> <name>". The
# screen goes first.
list_lights() {
    local dir type found=""
    if [ "$OS" = "Darwin" ]; then
        command -v brightness >/dev/null 2>&1 &&
            brightness -l 2>/dev/null | awk '/: brightness [0-9]/{ printf "macos:%d %.0f Screen\n", $2, $NF * 100; exit }'
        return
    fi
    # Some laptops have several for the same screen. This order is what the
    # documentation of the kernel recommends.
    for type in firmware platform raw; do
        for dir in /sys/class/backlight/*; do
            [ -z "$found" ] && [ "$(cat "$dir/type" 2>/dev/null)" = "$type" ] || continue
            found=1
            echo "backlight:${dir##*/} $(sysfs_level "$dir") Screen"
        done
    done
    [ -z "$found" ] && command -v ddcutil >/dev/null 2>&1 && cached 300 read_ddc
    for dir in /sys/class/leds/*kbd_backlight*; do
        [ -r "$dir/brightness" ] && echo "leds:${dir##*/} $(sysfs_level "$dir") Keyboard"
    done
}

sysfs_level() {
    local now max
    read -r now < "$1/brightness"
    read -r max < "$1/max_brightness"
    [ "${max:-0}" -gt 0 ] && echo $(((now * 100 + max / 2) / max)) || echo 0
}

# Asks a separate screen, which takes about a second
read_ddc() {
    # VCP 10 C <now> <max>
    ddcutil getvcp 10 --brief 2>/dev/null | awk '$1 == "VCP" && $5 > 0 { printf "ddc:%d %.0f Screen\n", $5, $4 * 100 / $5; exit }'
}

gadget_status() {
    local id percent _
    read -r id percent _ < <(list_lights)
    case "$id" in
        ''|leds:*) ;;
        *) echo "$percent%" ;;
    esac
}
