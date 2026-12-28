. "$ROOT/lib/fun.sh"

NAME="Pet"
LABEL="PET:"
CATEGORY="Fun"
ABOUT="It feels what your computer feels. It sleeps while you're away, and panics while something compiles."
MENU="How it is, and give it something to eat"
MENU_SIZE=50x16

# Prints "<face> <tab> <colour> <tab> <what it says>"
mood() {
    local fed=0 now activity cpu mem temp
    now=$(date +%s)
    { read -r fed _ < "$(state_file)"; } 2>/dev/null
    activity=$(last_activity)
    cpu=$(value_of cpu) mem=$(value_of mem) temp=$(value_of temp)
    # shellcheck disable=SC2009 # pgrep can't do several names everywhere
    if ps -A -o comm= 2>/dev/null | grep -qE '^(emerge|cc1plus|rustc|ebuild\.sh)$'; then printf '(=ⱺ_ⱺ=)\tred\tSomething is compiling! Everything is on fire!\n'
    elif [ "${temp:-0}" -ge 85 ]; then printf "(=;ω;=)\tred\tIt is far too hot in here.\n"
    elif [ "${cpu:-0}" -ge 80 ]; then printf "(=>_<=)\tyellow\tSo much to do, so little time.\n"
    elif [ "${mem:-0}" -ge 85 ]; then printf "(=@.@=)\tyellow\tIt can't remember one more thing.\n"
    elif [ $((now - fed)) -lt 300 ]; then printf "(=^ω^=)\tgreen\tThat was delicious.\n"
    elif [ -n "$activity" ] && [ $((now - activity)) -gt 600 ]; then printf "(=-.-=)zzz\tdefault\tIt fell asleep, because nobody was here.\n"
    else printf "(=^.^=)\tdefault\tAll is well.\n"; fi
}

gadget_status() {
    local face colour
    IFS=$'\t' read -r face colour _ < <(mood)
    paint "$colour" "$face"
}
