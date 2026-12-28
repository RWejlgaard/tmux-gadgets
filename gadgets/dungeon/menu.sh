FOOTER="arrows move and fight   n start over   q close"
WIDTH=56 HEIGHT=15
story=""

# The map has a string for each row. Monsters are in arrays of their own.
monsters() {
    { ps -A -o rss= -o comm= 2>/dev/null || ps -o rss,comm; } | awk '
        $1 ~ /^[0-9]+$/ { size = $1; $1 = ""; sub(/^ +/, ""); sub(/.*\//, ""); if ($0 ~ /^[A-Za-z]/) sum[$0] += size }
        END { for (name in sum) print int(sum[name] / 1024), name }' | sort -rn | head -n 12
}

# free_spot: sets spot_x and spot_y to an empty place
free_spot() {
    while :; do
        spot_x=$((RANDOM % (WIDTH - 2) + 1)) spot_y=$((RANDOM % (HEIGHT - 2) + 1))
        [ "${map[$spot_y]:$spot_x:1}" = . ] && [ "$spot_x $spot_y" != "$x $y" ] && ! monster_at "$spot_x" "$spot_y" && return
    done
}

# put <x> <y> <character>
put() {
    map[$2]="${map[$2]:0:$1}$3${map[$2]:$(($1 + 1))}"
}

new_floor() {
    local i row column gap size name list=()
    map=() m_x=() m_y=() m_health=() m_name=()
    for ((row = 0; row < HEIGHT; row++)); do
        printf -v i '%*s' "$WIDTH" ""
        if [ "$row" -eq 0 ] || [ "$row" -eq $((HEIGHT - 1)) ]; then map+=("${i// /#}")
        else i=${i// /.}; map+=("#${i:2}#"); fi
    done
    # Walls from top to bottom, with a door in each of them
    for column in $((RANDOM % 8 + 12)) $((RANDOM % 8 + 32)); do
        gap=$((RANDOM % (HEIGHT - 4) + 2))
        for ((row = 1; row < HEIGHT - 1; row++)); do [ "$row" -ne "$gap" ] && put "$column" "$row" '#'; done
    done
    x=2 y=$((HEIGHT / 2))
    free_spot; put "$spot_x" "$spot_y" '>'
    free_spot; put "$spot_x" "$spot_y" '!'
    for i in 1 2 3; do free_spot; put "$spot_x" "$spot_y" '$'; done
    while read -r size name; do list+=("$size $name"); done < <(monsters)
    for ((i = 0; i < 3 + floor / 2 && i < 8 && ${#list[@]} > 0; i++)); do
        name=${list[$((RANDOM % ${#list[@]}))]}
        free_spot
        m_x+=("$spot_x") m_y+=("$spot_y") m_name+=("${name#* }")
        size=${name%% *}
        m_health+=($((size > 2000 ? 4 : (size > 500 ? 3 : (size > 100 ? 2 : 1)))))
    done
}

# monster_at <x> <y>: sets found to its number
monster_at() {
    local i
    for ((i = 0; i < ${#m_x[@]}; i++)); do
        [ "${m_health[$i]}" -gt 0 ] && [ "${m_x[$i]}" -eq "$1" ] && [ "${m_y[$i]}" -eq "$2" ] && { found=$i; return 0; }
    done
    return 1
}

save_hero() {
    [ "$floor" -gt "$deepest" ] && deepest=$floor
    echo "$health $floor $gold $deepest" | save_state
}

draw() {
    local row line i
    printf '\n  %s   floor %s   %s gold   %sdeepest %s%s\n' "$(coloured 1 "$(times "$health" ♥)")" "$floor" "$gold" "$DIM" "$deepest" "$RESET"
    for ((row = 0; row < HEIGHT; row++)); do
        line=${map[$row]}
        for ((i = 0; i < ${#m_x[@]}; i++)); do
            [ "${m_health[$i]}" -gt 0 ] && [ "${m_y[$i]}" -eq "$row" ] && line="${line:0:${m_x[$i]}}${m_name[$i]:0:1}${line:$((${m_x[$i]} + 1))}"
        done
        [ "$row" -eq "$y" ] && line="${line:0:$x}@${line:$((x + 1))}"
        printf '  %s\n' "$line" | sed "s/#/${ESC}[2m#$RESET/g; s/@/${ESC}[1;32m@$RESET/; s/\\$/${ESC}[33m\$$RESET/g; s/!/${ESC}[35m!$RESET/; s/>/${ESC}[36m>$RESET/"
    done
    printf '\n  %s\n' "${story:0:$((COLS - 4))}"
}

# The ones that are near come closer, or hit you
monsters_move() {
    local i dx dy to_x to_y found
    for ((i = 0; i < ${#m_x[@]}; i++)); do
        [ "${m_health[$i]}" -gt 0 ] || continue
        dx=$((x - m_x[i])) dy=$((y - m_y[i]))
        if [ $((dx * dx + dy * dy)) -eq 1 ]; then
            if [ $((RANDOM % 3)) -eq 0 ]; then
                health=$((health - 1)) story="${m_name[$i]} hits you."
            fi
            continue
        fi
        [ $((dx * dx + dy * dy)) -lt 80 ] && [ $((RANDOM % 4)) -gt 0 ] || continue
        to_x=${m_x[$i]} to_y=${m_y[$i]}
        if [ $((dx * dx)) -gt $((dy * dy)) ]; then to_x=$((to_x + (dx > 0 ? 1 : -1))); else to_y=$((to_y + (dy > 0 ? 1 : -1))); fi
        [ "${map[$to_y]:$to_x:1}" = '#' ] || monster_at "$to_x" "$to_y" && continue
        m_x[i]=$to_x m_y[i]=$to_y
    done
}

on_key() {
    local to_x=$x to_y=$y found
    [ "$1" = n ] && { health=5 floor=1 gold=0 story="Here we go again."; new_floor; save_hero; return; }
    [ "$health" -gt 0 ] || return
    case "$1" in
        Left|h) to_x=$((x - 1)) ;;
        Right|l) to_x=$((x + 1)) ;;
        Up|k) to_y=$((y - 1)) ;;
        Down|j) to_y=$((y + 1)) ;;
        *) return ;;
    esac
    story=""
    if monster_at "$to_x" "$to_y"; then
        if [ $((RANDOM % 4)) -eq 0 ]; then story="You miss ${m_name[$found]}."
        else
            m_health[found]=$((m_health[found] - 1)) story="You hit ${m_name[$found]}."
            if [ "${m_health[$found]}" -eq 0 ]; then gold=$((gold + 5)) story="${m_name[$found]} is defeated. The real one didn't notice."; fi
        fi
    else
        case "${map[$to_y]:$to_x:1}" in
            '#') return ;;
            '$') gold=$((gold + 10)) story="10 gold."; put "$to_x" "$to_y" . ;;
            '!') [ "$health" -lt 9 ] && health=$((health + 2 > 9 ? 9 : health + 2)); story="A potion. You feel better."; put "$to_x" "$to_y" . ;;
            '>') floor=$((floor + 1)) story="You go down. It smells of old logs."; new_floor; save_hero; return ;;
        esac
        x=$to_x y=$to_y
    fi
    monsters_move
    if [ "$health" -le 0 ]; then
        health=0 story="You died on floor $floor with $gold gold. Press n."
    fi
    save_hero
}

load_hero
new_floor
[ "$health" -gt 0 ] && story="Find the > to go down." || story="You died here. Press n to start over."
ui_loop
