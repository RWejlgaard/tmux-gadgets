page() {
    local size busy name number text sum=0 count=0 lines=""
    while read -r size busy name; do
        read -r number text < <(review "$size" "$busy" "$name")
        sum=$((sum + number * 10)) count=$((count + 1))
        lines+=$(printf '%-18s %s  %s' "${name:0:18}" "$(coloured 3 "$(stars "$number")")" "$text")$'\n'
    done < <(cached 300 list_reviewers)
    [ "$count" -gt 0 ] || { echo "Checking..."; return; }
    printf '%s.%s out of 5, from %s programs\n\n%s' $((sum / count / 10)) $((sum / count % 10)) "$count" "$lines"
}

show_page
