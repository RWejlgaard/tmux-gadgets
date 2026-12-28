. "$ROOT/lib/system.sh"

NAME="Clutter"
LABEL="TMP:"
CATEGORY="System"
ABOUT="How much room is taken by downloads you've forgotten, caches and build folders of old projects."
MENU="The largest ones, and go there or put them in the trash"
MENU_SIZE=80x22
SETTINGS=(
    "from|Show from (GB)|number|5"
    "days|Not touched for (days)|number|30"
    "downloads|Folders with things to throw away|text|~/Downloads ~/.cache"
    "projects|Folders with projects|text|~"
    "depth|How many folders deep|number|4"
    "builds|Folders that can be made again|text|node_modules target .venv venv .tox .gradle __pycache__"
)

# Prints "<kilobytes> <tab> <path>" for each one, the largest first
find_clutter() {
    local days folder name names=()
    days=$(setting days)
    while IFS= read -r name; do names+=(${names[@]+-o} -name "$name"); done < <(words "$(setting builds)")
    {
        words "$(setting downloads)" | while IFS= read -r folder; do
            find "$(expand_path "$folder")" -mindepth 1 -maxdepth 1 -mtime "+$days" 2>/dev/null
        done
        # In a home folder, the ones with a dot are for programs. Those have their own
        # node_modules, which have to stay.
        [ "${#names[@]}" -gt 0 ] && words "$(setting projects)" | while IFS= read -r folder; do
            folder=$(expand_path "$folder")
            find "$folder" -mindepth 1 -maxdepth "$(setting depth)" \
                \( -type d \( "${names[@]}" \) -mtime "+$days" -print -prune \) -o \( -type d \( "${names[@]}" \) -prune \) -o \( -path "$folder/.*" -prune \) 2>/dev/null
        done
    } | sort -u | tr '\n' '\0' | xargs -0 du -sk 2>/dev/null | sort -rn | head -n 200
}

gadget_status() {
    local size
    size=$(cached 21600 find_clutter | awk '{ n += $1 } END { printf "%.0f", n / 1048576 }')
    [ "$size" -ge "$(setting from)" ] && echo "$size GB"
}
