FOOTER="arrows move   space mark   q close"
CELL=14
at=12
deal

draw() {
    local row part i text style marks border
    load_marks
    printf '\n  %s%s%s   %s\n\n' "$BOLD" "$NAME" "$RESET" "$([ "$(best_line)" -eq 5 ] && coloured 2 "BINGO!")"
    for ((row = 0; row < 5; row++)); do
        # Every square has two lines for its text
        for part in 0 1 2; do
            printf '  '
            for ((i = row * 5; i < row * 5 + 5; i++)); do
                text=${SQUARES[${card[$i]}]}
                [ "$i" -eq 12 ] && text="FREE"
                if [ "${#text}" -gt $((CELL - 2)) ]; then
                    border=${text:0:$((CELL - 1))} border=${border% *}
                    if [ "$part" -eq 0 ]; then text=$border; elif [ "$part" -eq 1 ]; then text=${text:$((${#border} + 1))}; fi
                elif [ "$part" -eq 1 ]; then text=""; fi
                [ "$part" -eq 2 ] && text=""
                style=""
                [ "${marks:$i:1}" = 1 ] && style="${ESC}[30;42m"
                [ "$i" -eq "$at" ] && style+=$REV
                [ "$part" -eq 2 ] && style=""
                printf '%s %-*s%s ' "$style" $((CELL - 1)) "${text:0:$((CELL - 2))}" "$RESET"
            done
            printf '\n'
        done
    done
}

on_key() {
    local marks
    case "$1" in
        Left|h) [ $((at % 5)) -gt 0 ] && at=$((at - 1)) ;;
        Right|l) [ $((at % 5)) -lt 4 ] && at=$((at + 1)) ;;
        Up|k) [ "$at" -ge 5 ] && at=$((at - 5)) ;;
        Down|j) [ "$at" -lt 20 ] && at=$((at + 5)) ;;
        Space|Enter)
            [ "$at" -eq 12 ] && return
            load_marks
            echo "$(date +%Y-%m-%d) ${marks:0:$at}$((1 - ${marks:$at:1}))${marks:$((at + 1))}" | save_state
            ;;
    esac
}

on_click() {
    local column=$((($1 - 3) / (CELL + 1))) row=$((($2 - 4) / 3))
    [ "$1" -ge 3 ] && [ "$2" -ge 4 ] && [ "$column" -lt 5 ] && [ "$row" -lt 5 ] || return
    at=$((row * 5 + column))
    on_key Space
}

ui_loop
