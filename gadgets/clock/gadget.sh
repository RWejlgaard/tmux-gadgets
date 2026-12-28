NAME="Clock"
CATEGORY="Time"
ABOUT="The time, in the format of strftime(3)."
MENU="Calendar with week numbers"
MENU_SIZE=42x17
SETTINGS=(
    "format|Format|text|%H:%M:%S"
)

# tmux fills in the time itself, so that it's right whenever the status bar is
# drawn. It takes the format from an option.
gadget_status() {
    local format
    format=$(setting format)
    [ "$(tmux show-options -gqv @gadgets-clock-format 2>/dev/null)" = "$format" ] ||
        tmux set-option -g @gadgets-clock-format "$format" 2>/dev/null
    echo '#{T:@gadgets-clock-format}'
}
