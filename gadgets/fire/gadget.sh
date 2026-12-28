. "$ROOT/lib/fun.sh"

NAME="Fireplace"
CATEGORY="Fun"
ABOUT="Burns hotter when the processor is busier."
MENU="Sit by it"
MENU_SIZE=54x18

gadget_status() {
    local cpu
    cpu=$(value_of cpu)
    cpu=${cpu:-0}
    if [ "$cpu" -ge 75 ]; then paint red "((((^^^^))))"
    elif [ "$cpu" -ge 40 ]; then paint colour208 "(((^^^)))"
    elif [ "$cpu" -ge 10 ]; then paint yellow "((^^))"
    else paint colour130 "(^)"; fi
}
