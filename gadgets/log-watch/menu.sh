GRAPH_UNIT=""
GRAPH_ZOOM=5
FILE=$(expand_path "$(setting file)")
FOOTER="o open the file   q close"

details() {
    local line
    if [ ! -r "$FILE" ]; then
        printf '  Fill in a file in the settings of this gadget.\n'
        return
    fi
    tail -c 1000000 "$FILE" | grep -iE -e "$(setting pattern)" | tail -n $(($1 > 2 ? $1 - 1 : 1)) | while IFS= read -r line; do
        line=${line//[[:cntrl:]]/ }
        printf '  %s\n' "${line:0:$((COLS - 4))}"
    done
}

on_key() {
    [ "$1" = o ] && [ -r "$FILE" ] && in_window "${FILE##*/}" less -R +G "$FILE"
}

graph_menu
