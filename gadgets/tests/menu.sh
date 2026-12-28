FILE=$(results_file)

draw() {
    local failed="" passed=""
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    if [ ! -f "$FILE" ]; then
        printf '  This project has no results yet. In the settings of this gadget you can fill\n  in which file your test tool writes them to.\n'
        return
    fi
    read -r failed passed < <(count_results "$FILE")
    printf '  %s failed, %s passed   %s%s, %s ago%s\n\n' "${failed:-?}" "${passed:-?}" "$DIM" "${FILE##*/}" "$(duration $(($(date +%s) - $(file_time "$FILE"))))" "$RESET"
    if head -c 2000 "$FILE" | grep -q '<testsuite'; then
        tr '\n' ' ' < "$FILE" | sed 's/</\n</g' | awk '
            function text(name, s) {
                if (!match($0, " " name "=\"[^\"]*")) return ""
                s = substr($0, RSTART, RLENGTH); sub(/^[^"]*"/, "", s)
                gsub(/&lt;/, "<", s); gsub(/&gt;/, ">", s); gsub(/&quot;/, "\"", s); gsub(/&#10;/, " ", s); gsub(/&amp;/, "\\&", s)
                return s
            }
            /^<testcase / { test = text("name"); group = text("classname") }
            /^<(failure|error)[ >]/ { print "● " test (group == "" ? "" : "  (" group ")"); if ((why = text("message")) != "") print "    " why }'
    else
        tail -n $((ROWS - 6)) "$FILE" | sed $'s/\e\\[[0-9;]*m//g'
    fi | tr -d '\000-\010\013-\037' | while IFS= read -r line; do
        case "$line" in
            '● '*) printf '  %s[31m●%s %s\n' "$ESC" "$RESET" "${line:2:$((COLS - 6))}" ;;
            *) printf '  %s\n' "${line:0:$((COLS - 4))}" ;;
        esac
    done
}

FOOTER="e open the file   q close"

on_key() {
    [ "$1" = e ] && [ -f "$FILE" ] && edit_file "$FILE"
}

ui_loop
