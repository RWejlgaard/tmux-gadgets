FOOTER="w put a log on it   q close"
logs=0

draw() {
    local cpu
    cpu=$(value_of cpu)
    [ "$logs" -gt 0 ] && logs=$((logs - 1))
    awk -v rows=$((ROWS - 3)) -v cols=$((COLS - 1)) -v heat=$((${cpu:-0} + logs * 6)) -v seed="$RANDOM" -v esc="$ESC" 'BEGIN {
        srand(seed)
        split("52 88 124 160 202 208 214 220 226 230", colour, " "); split(". : ^ * x s S # $ @", shape, " ")
        power = 4 + (heat > 100 ? 100 : heat) / 12
        for (x = 0; x < cols; x++) below[x] = (x > cols / 4 && x < cols * 3 / 4) ? power + rand() * 3 : 0
        # From the bottom to the top, every flame a bit cooler than what is below it
        for (y = rows; y > 0; y--) {
            line = ""
            for (x = 0; x < cols; x++) {
                now[x] = (below[x - 1] + below[x] * 2 + below[x + 1]) / 4 - rand() * 1.5
                if (now[x] < 0) now[x] = 0
                i = int(now[x]); if (i > 10) i = 10
                line = line (i > 0 ? esc "[38;5;" colour[i] "m" shape[i] : " ")
            }
            for (x = 0; x < cols; x++) below[x] = now[x]
            out[y] = line esc "[m"
        }
        for (y = 1; y <= rows; y++) print out[y]
    }'
    printf '%*s%s\n' $((COLS / 4)) "" "$(coloured 94 '=(@)====(@)=====(@)====')"
}

on_key() {
    [ "$1" = w ] && logs=20
}

REFRESH=1
ui_loop
