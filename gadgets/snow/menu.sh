draw() {
    awk -v rows=$((ROWS - 1)) -v cols=$((COLS - 1)) -v time="$SECONDS" -v depth="$(depth)" 'BEGIN {
        ground = rows - 1 - int(depth / 10)
        for (y = 0; y < rows; y++) {
            line = ""
            for (x = 0; x < cols; x++) {
                # Every column falls at a speed of its own
                fall = y - time * (1 + x * 7 % 3) + 1000
                chance = (x * x * 31 + fall * fall * 17 + x * fall * 7) % 211
                tree = x - cols + 14; high = y - ground + 6
                if (y >= ground) line = line (y == ground && (x * 31) % 7 < 3 ? " " : "█")
                else if (high >= 0 && high < 5 && tree >= -high && tree <= high) line = line "^"
                else if (high == 5 && tree == 0) line = line "|"
                else line = line (chance < 6 + depth / 4 ? (x % 3 ? "." : "*") : " ")
            }
            print line
        }
    }'
}

REFRESH=1
ui_loop
