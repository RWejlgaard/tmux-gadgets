. "$ROOT/lib/system.sh"

NAME="Log watch"
LABEL="ERRORS:"
CATEGORY="Development"
ABOUT="Counts new lines in a log file that match a pattern."
MENU="History and the last lines"
MENU_SIZE=90x28
SETTINGS=(
    "file|File|text|"
    "pattern|Pattern (extended regular expression)|text|error|fatal"
    "minutes|In the last (minutes)|number|5"
    "warn|Yellow from|number|1"
    "crit|Red from|number|10"
)

# Counts what was added to the file since the last time, and prints how many lines matched
# in the last minutes. The state has "at <file> <bytes>", and "<time> <matches>" lines.
count_matches() {
    local file size=0 before="" offset=0 count=0 state now
    file=$(expand_path "$(setting file)")
    [ -r "$file" ] && [ -f "$file" ] || return 1
    state=$(state_file)
    now=$(date +%s)
    size=$(wc -c < "$file")
    size=$((size))
    { IFS= read -r before < "$state"; } 2>/dev/null
    offset=${before##* } before=${before% *}
    if [ "$before" != "at $file" ]; then
        # Only from now on
        offset=$size
        rm -f "$state"
    fi
    # It has started over
    [ "$offset" -gt "$size" ] && offset=0
    # Not more than a few megabytes at once
    [ $((size - offset)) -gt 5000000 ] && offset=$((size - 5000000))
    [ "$size" -gt "$offset" ] &&
        count=$(tail -c +$((offset + 1)) "$file" | head -c $((size - offset)) | grep -ciE -e "$(setting pattern)")
    {
        echo "at $file $size"
        tail -n +2 "$state" 2>/dev/null | awk -v from=$((now - $(setting minutes) * 60)) '$1 > from'
        [ "$count" -gt 0 ] && echo "$now $count"
    } | save_state
    tail -n +2 "$state" | awk '{ n += $2 } END { print n + 0 }'
}

gadget_status() {
    local count
    count=$(count_matches) || return
    record "$count"
    [ "$count" -gt 0 ] && paint "$(level "$count")" "$count in $(setting minutes)m"
}
