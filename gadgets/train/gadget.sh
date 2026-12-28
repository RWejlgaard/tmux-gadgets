. "$ROOT/lib/fun.sh"

NAME="Steam engine"
CATEGORY="Fun"
ABOUT="Crosses the status bar when a command in another pane that took long is done."
MENU="The last arrivals, and send one"
MENU_SIZE=64x17
SETTINGS=(
    "after|Commands that take longer than (seconds)|number|60"
    "width|Width of the track|number|40"
)

# Keeps "<time> <command>" for each command that finished. The gadget for jobs knows how to
# see that. It keeps its notes under the name of this one, so they don't get in each other's
# way.
watch_arrivals() {
    local before after
    before=$(awk '$4 != "-" { print $1, $4 }' "$(state_file)" 2>/dev/null)
    after=$(
        minimum=$(setting after)
        load_gadget jobs || exit
        GADGET=train SETTING_after=$minimum
        update_jobs | awk '$4 != "-" { print $1, $4, $2 }'
    )
    printf '%s\n' "$after" | while read -r id time name; do
        [ -n "$time" ] || continue
        case $'\n'"$before"$'\n' in *$'\n'"$id $time"$'\n'*) ;; *) echo "$time $name" ;; esac
    done | arrive
}

# Adds lines to the list of arrivals
arrive() {
    { cat; head -n 20 "$(state_file arrivals)" 2>/dev/null; } | save_state arrivals
}

gadget_status() {
    local time="" width train="[##]=[##]=[##]==OOo" smoke="~ ~  ~ " line at
    [ -n "$NO_RECORD" ] || watch_arrivals
    { read -r time _ < "$(state_file arrivals)"; } 2>/dev/null
    [ -n "$time" ] || return
    width=$(setting width)
    # It drives two columns a second, to the right
    at=$((($(date +%s) - time) * 2))
    [ "$at" -lt $((width + ${#train})) ] || return
    printf -v line '%*s' $((width + ${#train})) ""
    # What is past the ends of the track doesn't show
    line="${line:0:$at}$train${line}"
    line=${line:${#train}:$width}
    [ "$at" -gt 8 ] && line="${smoke:0:7}${line:7}"
    printf '%s\n' "$line"
}
