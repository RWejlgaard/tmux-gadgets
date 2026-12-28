. "$ROOT/lib/fun.sh"

NAME="Magic 8 ball"
LABEL="8:"
CATEGORY="Fun"
ABOUT="For questions like whether to deploy on a Friday."
MENU="Ask it"
MENU_SIZE=48x17

ANSWERS=("it is certain" "without a doubt" "yes, but take a backup" "signs point to yes" "ship it" "ask again later" "better not tell you now"
    "the logs are unclear" "concentrate and ask again" "check staging first" "don't count on it" "my reply is no" "outlook not so good" "very doubtful" "not on a Friday")

gadget_status() {
    local answer=""
    { IFS= read -r answer < "$(state_file)"; } 2>/dev/null
    echo "${answer:-ask me}"
}
