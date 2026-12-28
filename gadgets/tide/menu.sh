draw() {
    local percent way
    read -r percent way < <(tide)
    awk -v percent="$percent" -v rows=$((ROWS - 3)) -v cols=$((COLS - 1)) -v time="$SECONDS" -v esc="$ESC" 'BEGIN {
        sea = rows - int(rows * percent / 110)
        for (y = 1; y <= rows; y++) {
            line = ""
            # The beach goes up to the right
            beach = int(cols * (1 - (y - 2) / rows) + cols / 6)
            for (x = 0; x < cols; x++) {
                if (x > beach) line = line esc "[33m."
                else if (y >= sea) line = line esc "[34m" ((x * 7 + y * 3 + time) % 5 ? "~" : (y == sea ? "^" : "-"))
                else line = line " "
            }
            print line esc "[m"
        }
    }'
    printf '  %s%% full, %s\n' "$percent" "$way"
}

REFRESH=1
ui_loop
