. "$ROOT/lib/fun.sh"

NAME="Dungeon"
LABEL="DUNGEON:"
CATEGORY="Fun"
ABOUT="A small dungeon where the monsters are your largest programs. Beating one does nothing to the program."
MENU="Play"
MENU_SIZE=62x24

# The state has "<health> <floor> <gold> <deepest floor>"
load_hero() {
    health=5 floor=1 gold=0 deepest=1
    { read -r health floor gold deepest < "$(state_file)"; } 2>/dev/null
}

gadget_status() {
    local health floor gold deepest
    load_hero
    echo "$(paint red "$(times "$health" ♥)") floor $floor"
}
