# Runs when the gadget is clicked. Remove this file if it doesn't have a menu.

# Prints the contents, and is called again every REFRESH seconds. There's room for
# ROWS lines of COLS columns.
draw() {
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    who | sed 's/^/  /'
}

ui_loop
