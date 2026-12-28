. "$ROOT/lib/fun.sh"

NAME="Fortune cookie"
CATEGORY="Fun"
ABOUT="One a day. It stays closed until you crack it."
MENU="Crack it"
MENU_SIZE=62x14

FORTUNES=("The answer is in the manual, on the page you skipped." "Someone will soon thank you for a comment you wrote."
    "A long build is a good time for a short walk." "The bug is not where you are looking." "You will find something in a jacket pocket, or in /tmp."
    "Patience is a virtue, but set a timeout." "Today is a good day to delete code." "A backup you have not tested is a wish."
    "You will meet a tall, dark process." "He who commits on Friday works on Saturday." "Your next idea needs only half of what you plan for it."
    "A small typo will teach you something large." "The cloud is someone else's jacket pocket." "Beware of a stranger with root."
    "Fortune favours the documented." "You will soon close a tab from last spring." "What you call temporary will outlive you."
    "Rest is also progress." "The shortest way is through the logs." "Two pull requests diverge in a wood. Rebase."
    "Good things come to those who await." "Ask the question. Everyone wonders the same." "A watched pipeline never finishes."
    "The test that annoys you is right." "Your handwriting would improve with a keyboard." "Something you wrote years ago still works. Do not touch it."
    "Name it well and half the work is done." "Luck is a cache that happens to be warm." "Soon you will explain this to a rubber duck." "An old friend will send you a very long log.")

opened() {
    [ "$(cat "$(state_file)" 2>/dev/null)" = "$(date +%Y-%m-%d)" ]
}

today_fortune() {
    pick "$(number_for "cookie $(id -un) $(date +%Y-%m-%d)")" "${FORTUNES[@]}"
}

gadget_status() {
    if opened; then echo "(_/ /_)"; else paint yellow "(_) unopened"; fi
}
