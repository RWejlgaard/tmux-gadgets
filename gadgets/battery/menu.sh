details() {
    if [ "$OS" = "Darwin" ]; then
        pmset -g batt 2>/dev/null | tr '\t' ' ' | sed 's/ (id=[0-9]*)//; s/ present: true//; s/^ */  /'
        return
    fi
    local file
    for file in /sys/class/power_supply/BAT*/uevent; do
        [ -r "$file" ] || continue
        awk -F= -v dim="$DIM" -v reset="$RESET" '
            { sub(/^POWER_SUPPLY_/, "", $1); v[$1] = $2 }
            END {
                watts = v["POWER_NOW"] / 1e6
                if (!watts) watts = v["CURRENT_NOW"] * v["VOLTAGE_NOW"] / 1e12
                if (watts < 0) watts = -watts
                full = v["CHARGE_FULL"] + v["ENERGY_FULL"]
                design = v["CHARGE_FULL_DESIGN"] + v["ENERGY_FULL_DESIGN"]
                printf "  %s%s%s at %.1fW", dim, v["STATUS"], reset, watts
                if (design) printf "   %sHealth%s %d%%", dim, reset, full * 100 / design + 0.5
                if (v["CYCLE_COUNT"] > 0) printf "   %sCycles%s %d", dim, reset, v["CYCLE_COUNT"]
                print ""
            }' "$file"
        break
    done
    if command -v powerprofilesctl >/dev/null 2>&1; then
        printf '  %sPower profile%s %s\n' "$DIM" "$RESET" "$(powerprofilesctl get 2>/dev/null)"
    fi
}

next_power_profile() {
    command -v powerprofilesctl >/dev/null 2>&1 || return
    local current next
    current=$(powerprofilesctl get 2>/dev/null)
    # Listed as "  performance:" and "* balanced:"; wraps around at the end
    next=$(powerprofilesctl list 2>/dev/null | awk -v current="$current" '
        /^[* ] [a-z-]+:$/ { name = $NF; sub(/:$/, "", name); p[n++] = name }
        END { for (i = 0; i < n; i++) if (p[i] == current) print p[(i + 1) % n] }')
    [ -n "$next" ] && powerprofilesctl set "$next" >/dev/null 2>&1
}

on_key() {
    [ "$1" = p ] && next_power_profile
}

command -v powerprofilesctl >/dev/null 2>&1 && FOOTER="p power profile   q close"
graph_menu
