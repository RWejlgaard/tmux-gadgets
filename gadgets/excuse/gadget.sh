. "$ROOT/lib/fun.sh"

NAME="Excuse"
CATEGORY="Fun"
ABOUT="A fresh excuse every hour."
MENU="Copy it, or get another one"
MENU_SIZE=66x10

EXCUSES=("It's probably DNS" "It works on my machine" "That's a caching issue" "The tests were green yesterday"
    "Someone must have changed the config" "It's a known issue upstream" "That's only in staging" "I was waiting for the review"
    "The build agent was out of disk" "It's a race condition, so it depends" "The documentation is out of date" "It's fixed in the next version"
    "My container was still pulling" "That's expected behaviour" "I was rebasing" "The certificate expired overnight" "It's a time zone thing"
    "I thought that ticket was yours" "It only happens on Mondays" "The logs were rotated just before" "It must be a cosmic ray"
    "The intern... we don't have an intern" "My cat deployed it" "There was an update" "That feature is behind a flag" "It's eventually consistent")

# The state has how many more you asked for, and in which hour
this_excuse() {
    local hour extra=0 before=""
    hour=$(date +%Y-%m-%d-%H)
    { read -r before extra < "$(state_file)"; } 2>/dev/null
    [ "$before" = "$hour" ] || extra=0
    pick $(($(number_for "$hour") + extra)) "${EXCUSES[@]}"
}

gadget_status() {
    echo "\"$(this_excuse)\""
}
