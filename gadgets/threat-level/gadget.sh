. "$ROOT/lib/fun.sh"

NAME="Threat level"
LABEL="THREAT:"
CATEGORY="Fun"
ABOUT="Rises with the number of root shells you have open."
MENU="Where they are"
MENU_SIZE=60x16

LEVELS=(LOW GUARDED ELEVATED HIGH SEVERE)
COLOURS=(green blue yellow colour208 red)

# Prints "<process> <terminal> <shell>" for each one
root_shells() {
    { ps -A -o user= -o pid= -o tty= -o comm= 2>/dev/null || ps -o user,pid,tty,comm; } | awk '
        $1 == "root" && $3 != "?" && $3 != "??" && $3 != "-" {
            name = $4; sub(/.*\//, "", name); sub(/^-/, "", name)
            if (name ~ /^(ba|z|fi|da|k|tc|c|a)?sh$/) print $2, $3, name
        }'
}

gadget_status() {
    local count
    count=$(root_shells | grep -c .)
    [ "$count" -gt 4 ] && count=4
    paint "${COLOURS[$count]}" "${LEVELS[$count]}"
}
