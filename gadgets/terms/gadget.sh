. "$ROOT/lib/fun.sh"

NAME="Terms"
LABEL="TERMS:"
CATEGORY="Fun"
ABOUT="Asks you to accept the terms of your own terminal, which change every day."
MENU="Read them, or say that you did"
MENU_SIZE=72x20

CLAUSES=("You own everything you type here, and have to live with it." "The cursor may blink at any time, without notice."
    "By scrolling up you waive the right not to know." "Tabs open for 30 days become the property of the browser."
    "We do not collect data. We would not know where to put it." "Colours are for illustration only." "Exit codes are final. Appeals go to stderr."
    "Commands typed in anger can not be undone." "Any likeness to a working program is a coincidence." "You will water the plants while we are on holiday."
    "The word temporary means until 2038." "Neither party will mention the thing in production." "Pasting is at your own risk, as is the clipboard."
    "Vim may be left at any time, by those who know how." "Section 9 is intentionally left blank." "These terms are void where prohibited, and /dev/null.")

# The state has "<date> <accepted or declined>"
gadget_status() {
    local date="" answer=""
    { read -r date answer < "$(state_file)"; } 2>/dev/null
    if [ "$date" != "$(date +%Y-%m-%d)" ]; then paint yellow unread
    elif [ "$answer" = declined ]; then paint red declined
    fi
}
