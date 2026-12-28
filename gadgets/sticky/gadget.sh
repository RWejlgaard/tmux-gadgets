. "$ROOT/lib/system.sh"

NAME="Sticky note"
LABEL="NOTE:"
CATEGORY="Other"
ABOUT="One line that stays in view until you've done it."
MENU="Write it, and take it off"
MENU_SIZE=70x10
SETTINGS=(
    "empty|Without a note|show,hide|show"
)

gadget_status() {
    local note=""
    { IFS= read -r note < "$(state_file)"; } 2>/dev/null
    if [ -n "$note" ]; then paint yellow "$(plain "$note")"
    elif [ "$(setting empty)" = show ]; then echo "-"; fi
}
