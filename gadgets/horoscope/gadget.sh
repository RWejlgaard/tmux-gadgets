. "$ROOT/lib/fun.sh"

NAME="Horoscope"
CATEGORY="Fun"
ABOUT="What the stars say about your computer today, going by its name."
MENU="The whole reading"
MENU_SIZE=64x16

SIGNS=("the Fork" "the Daemon" "the Zombie" "the Pipe" "the Socket" "the Kernel" "the Shell" "the Orphan" "the Mutex" "the Cache" "the Root" "the Null")
READINGS=("Mercury is in /tmp" "Venus enters the swap" "Mars is in uninterruptible sleep" "Saturn returns 1"
    "Jupiter is rising, and so is the load" "The moon is in read-only" "Uranus lost its lease" "Neptune is out of inodes"
    "Mercury is in a detached HEAD" "Venus is waiting for a lock" "Mars opposes your firewall" "Saturn was not found"
    "Jupiter aligns to 4 KB" "The moon is dereferenced" "Pluto is deprecated")

today_number() {
    number_for "$(uname -n) $(date +%Y-%m-%d)"
}

gadget_status() {
    pick "$(today_number)" "${READINGS[@]}"
}
