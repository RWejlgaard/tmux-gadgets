. "$ROOT/lib/system.sh"

NAME="Keyboard layout"
LABEL="KEYS:"
CATEGORY="Hardware"
ABOUT="Which layout your keyboard has, before you type a password in the wrong one."
MENU="Switch to another one"
MENU_SIZE=60x14
NEEDS="KDE, GNOME, Sway, Hyprland, or setxkbmap on Linux"
SETTINGS=(
    "usual|Hide while it is|text|"
)

kde_keyboard() {
    has gdbus && gdbus call --session --dest org.kde.keyboard --object-path /Layouts --method "org.kde.KeyboardLayouts.$1" ${2:+"$2"} 2>/dev/null
}

# Prints "<current or -> <number> <name>" for each layout
list_layouts() {
    local text
    if [ "$OS" = Darwin ]; then
        defaults read com.apple.HIToolbox AppleSelectedInputSources 2>/dev/null |
            awk -F ' = ' '/KeyboardLayout Name/ { gsub(/[";]/, "", $2); print "current 0 " $2 }'
    elif text=$(kde_keyboard getLayoutsList) && [ -n "$text" ]; then
        # ([('us', '', 'English (US)'), ('dk', '', 'Danish')],)
        printf '%s\n' "$text" | awk -v now="$(kde_keyboard getLayout | grep -oE '[0-9]+,' | tr -d ,)" '{
            count = split($0, part, "\047")
            for (i = 2; i + 4 <= count; i += 6) {
                print (n + 0 == now + 0 ? "current" : "-"), n + 0, (part[i] != "" ? toupper(part[i]) : part[i + 4])
                n++
            }
        }'
    elif [ -n "$SWAYSOCK" ] && has swaymsg; then
        swaymsg -r -t get_inputs 2>/dev/null | awk '
            /"xkb_layout_names"/ { if (n) exit; inside = 1; next }
            inside && /\]/ { inside = 0 }
            inside { gsub(/^[ \t]*"|",?$/, ""); name[n++] = $0 }
            /"xkb_active_layout_index"/ { now = $2 + 0 }
            END { for (i = 0; i < n; i++) print (i == now ? "current" : "-"), i, name[i] }'
    elif [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && has hyprctl; then
        hyprctl devices 2>/dev/null | awk '/active keymap: / { sub(/.*active keymap: /, ""); print "current 0 " $0; exit }'
    elif [[ "$XDG_CURRENT_DESKTOP" = *GNOME* ]] && has gsettings; then
        # [('xkb', 'dk'), ('xkb', 'us')], with the current one first
        gsettings get org.gnome.desktop.input-sources mru-sources 2>/dev/null | awk '{
            n = split($0, part, "\047")
            for (i = 4; i <= n; i += 4) print (i == 4 ? "current" : "-"), i / 4 - 1, toupper(part[i])
        }'
    elif has setxkbmap; then
        setxkbmap -query 2>/dev/null | awk '/^layout:/ { split($2, name, ","); print "current 0 " toupper(name[1]) }'
    fi
}

gadget_status() {
    local name=""
    read -r _ _ name < <(list_layouts | grep '^current')
    [ -n "$name" ] && [ "$name" != "$(setting usual)" ] && plain "$name"
}
