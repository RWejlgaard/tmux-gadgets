. "$ROOT/lib/system.sh"

NAME="Disk full in"
LABEL="DISK FULL IN:"
CATEGORY="System"
ABOUT="When your disk is full if it goes on like this. It needs a day of history first."
MENU="How fast it's going, and what that is based on"
MENU_SIZE=66x15
SETTINGS=(
    "show|Show from (days before)|number|60"
    "warn|Yellow from (days before)|number|30"
    "crit|Red from (days before)|number|7"
)

# Prints "<days left or -> <GB per day> <days of history> <GB free>", from the samples
# that the disk gadget and this one have taken
predict() {
    local used free
    read -r used free < <(df -Pk / | awk 'NR == 2 { print $3 / 1048576, $4 / 1048576 }')
    [ -n "$free" ] || return
    # The disk gadget may be off
    [ -n "$(find "$STATE_DIR/samples/disk" -mmin -10 2>/dev/null)" ] || record "$used"
    cat "$STATE_DIR/samples/disk" "$STATE_DIR/samples/$GADGET" 2>/dev/null | awk -v free="$free" -v now="$(date +%s)" '
        # The line that fits best
        now - $1 < 7 * 86400 {
            x = ($1 - now) / 86400
            if (!n || x < first) first = x
            n++; sx += x; sy += $2; sxx += x * x; sxy += x * $2
        }
        END {
            if (n < 2 || -first < 1) { printf "- 0 %.1f %.0f\n", first ? -first : 0, free; exit }
            slope = (n * sxy - sx * sy) / (n * sxx - sx * sx)
            if (slope < 0.01) printf "- %.2f %.1f %.0f\n", slope, -first, free
            else printf "%.0f %.2f %.1f %.0f\n", free / slope, slope, -first, free
        }'
}

gadget_status() {
    local days=""
    read -r days _ < <(cached 600 predict)
    [ -n "$days" ] && [ "$days" != - ] && [ "$days" -le "$(setting show)" ] || return
    paint "$(level "$days")" "$days days"
}
