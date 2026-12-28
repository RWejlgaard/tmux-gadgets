LIST_ENTER="buy"

# price <number>: every next one costs 15% more
price() {
    awk -v first="$(cut -d '|' -f 2 <<< "${COMPANY[$1]}")" -v n="${owned[$1]}" 'BEGIN { printf "%.0f", first * 1.15 ^ n }'
}

header() {
    local time money line="" owned rate idle
    load_company
    earn
    save_company
    printf '  %s%s%s in the bank, %s a second at %s%% idle' "$BOLD" "$(amount "$money")" "$RESET" "$(amount "$rate")" "$idle"
}

items() {
    local time money line="" owned rate idle i entry cost
    load_company
    for ((i = 0; i < ${#COMPANY[@]}; i++)); do
        entry=${COMPANY[$i]} cost=$(price "$i")
        printf '%s\t%s\t%-22s %4s   %10s   +%s/s\n' "$i" "$([ "$money" -ge "$cost" ] && echo 2 || echo 8)" "${entry%%|*}" "${owned[$i]}" "$(amount "$cost")" "$(amount "${entry##*|}")"
    done
}

on_choose() {
    local time money line="" owned rate idle cost entry=${COMPANY[$1]}
    load_company
    earn
    cost=$(price "$1")
    if [ "$money" -ge "$cost" ]; then
        money=$((money - cost)) owned[$1]=$((owned[$1] + 1))
        save_company
        NOTICE="You bought: ${entry%%|*}."
    else
        NOTICE="You need $(amount $((cost - money))) more. Try doing nothing."
    fi
}

REFRESH=1
list_menu
