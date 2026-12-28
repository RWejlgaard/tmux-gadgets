. "$ROOT/lib/fun.sh"

NAME="Reviews"
CATEGORY="Fun"
ABOUT="What your programs think of your computer."
MENU="What the others say"
MENU_SIZE=74x20

# Prints "<megabytes> <% of a core> <name>" for the largest programs
list_reviewers() {
    { ps -A -o rss= -o pcpu= -o comm= 2>/dev/null || ps -o rss,comm | sed 's/ / 0 /'; } | awk '
        $1 ~ /^[0-9]+$/ && $1 > 5000 {
            size = $1; busy = $2; $1 = $2 = ""; sub(/^ +/, ""); sub(/.*\//, "")
            if ($0 == "ps" || $0 == "awk") next
            sum[$0] += size; cpu[$0] += busy
        }
        END { for (name in sum) printf "%d %d %s\n", sum[name] / 1024, cpu[name], name }' | sort -rn | head -n 12
}

# review <megabytes> <cpu> <name>: prints "<stars> <text>"
review() {
    local number
    number=$(number_for "$3 $(date +%Y-%m-%d)")
    if [ "$1" -gt 4000 ]; then
        echo "2 $(pick "$number" 'No room. I had to put things in the hall.' 'Asked for more memory. Got a look.' 'Small, but I have made it mine.')"
    elif [ "$2" -gt 50 ]; then
        echo "3 $(pick "$number" 'Fast, but it got warm in here.' 'They keep me busy. Is there a break room?' 'I never get to sit down.')"
    elif [ "$1" -gt 1000 ]; then
        echo "4 $(pick "$number" 'Spacious. The neighbours are loud.' 'Good service. The kernel said hello.' 'Would allocate again.')"
    else
        echo "$((number % 2 + 4)) $(pick "$number" 'Quiet place, slept all day.' 'Clean pages, friendly scheduler.' 'I came for a second and stayed for weeks.' 'No complaints, no signals.' 'Cosy. The cache was still warm.')"
    fi
}

# stars <number>
stars() {
    echo "$(times "$1" ★)$(times $((5 - $1)) ☆)"
}

gadget_status() {
    local list size busy name count number
    list=$(cached 300 list_reviewers)
    [ -n "$list" ] || return
    count=$(printf '%s\n' "$list" | grep -c .)
    read -r size busy name < <(printf '%s\n' "$list" | sed -n "$(($(date +%s) / 300 % count + 1))p")
    read -r number _ < <(review "$size" "$busy" "$name")
    echo "$(plain "$name") $(paint yellow "$(stars "$number")")"
}
