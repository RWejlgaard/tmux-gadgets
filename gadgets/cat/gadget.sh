. "$ROOT/lib/fun.sh"

NAME="Cat"
CATEGORY="Fun"
ABOUT="Walks around on your status bar, and sleeps on what is the warmest."
MENU="Stroke it"
MENU_SIZE=48x15

# Prints where it is, and what it does: "<zzz, plays or walks> <where>"
cat_place() {
    local cpu temp names=() name
    cpu=$(value_of cpu) temp=$(value_of temp)
    if [ "${cpu:-0}" -ge 40 ]; then echo "zzz CPU"
    elif [ "${temp:-0}" -ge 65 ]; then echo "zzz TEMP"
    else
        while read -r name _; do
            [[ "$name" = cat ]] || names+=("$name")
        done 2>/dev/null < "$STATE_DIR/visible"
        [ "${#names[@]}" -gt 0 ] || { echo "walks floor"; return; }
        name=$(pick $(($(date +%s) * 7 / 120)) "${names[@]}")
        [[ "$name" = folder:* ]] && name="a folder"
        pick $(($(date +%s) / 120)) "sits $name" "walks $name" "zzz $name"
    fi
}

gadget_status() {
    local what where
    read -r what where < <(cat_place)
    where=$(printf '%s' "$where" | tr '[:lower:]' '[:upper:]')
    case "$what" in
        zzz) echo "=^-.-^= zzz on $where" ;;
        walks) echo "=^..^=~ to $where" ;;
        *) echo "=^..^= on $where" ;;
    esac
}
