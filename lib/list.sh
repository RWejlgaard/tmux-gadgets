# A menu with a list to choose from.

# What on_choose does, for the footer, and what to show if there are no items
LIST_ENTER="choose"
LIST_EMPTY="Nothing here."
# The function that items has cached run, to say so while it's running
LIST_CHECK=""
# Shows below the list until the next key
NOTICE=""

LIST_IDS=() LIST_COLOURS=() LIST_TEXTS=()
list_selected=0 list_top=0 list_first_row=0 list_stale=1

# list_menu: runs the menu. Calls these functions:
#   items             prints a line for each item: <id> <tab> <colour> <tab> <text>.
#                     The colour is the number of one, for a dot in front of the text,
#                     or empty. Without an id it's a heading, which can't be selected.
#   on_choose <id>    optional, for Enter and for a click on the selected item
#   on_item <key> <id>   optional, for other keys. The id is empty if there are no items.
#   header            optional, prints what goes above the list
# It lists the items again every REFRESH seconds, and after every action.
list_menu() {
    FOOTER="${LIST_ENTER:+Enter $LIST_ENTER   }${FOOTER%q close}q close"
    ui_loop list_frame list_key list_click
}

# The id of the selected item
selected_id() {
    printf '%s\n' "${LIST_IDS[$list_selected]}"
}

list_load() {
    local line id rest old=${LIST_IDS[$list_selected]} i
    LIST_IDS=() LIST_COLOURS=() LIST_TEXTS=()
    # Not with read's own splitting, which skips empty fields
    while IFS= read -r line; do
        id=${line%%$'\t'*} rest=${line#*$'\t'}
        LIST_IDS+=("$id")
        LIST_COLOURS+=("${rest%%$'\t'*}")
        rest=${rest#*$'\t'}
        LIST_TEXTS+=("${rest//[[:cntrl:]]/ }")
    done < <(items)
    list_stale=0
    # Stay on the same item if it moved
    if [ -n "$old" ]; then
        for ((i = 0; i < ${#LIST_IDS[@]}; i++)); do
            [ "${LIST_IDS[$i]}" = "$old" ] && { list_selected=$i; return; }
        done
    fi
    [ "$list_selected" -ge "${#LIST_IDS[@]}" ] && list_selected=$((${#LIST_IDS[@]} - 1))
    [ "$list_selected" -lt 0 ] && list_selected=0
    [ -n "${LIST_IDS[$list_selected]}" ] || list_move 1 || list_move -1
}

# list_move <1|-1>: selects the next item that isn't a heading
list_move() {
    local i=$((list_selected + $1))
    while [ "$i" -ge 0 ] && [ "$i" -lt "${#LIST_IDS[@]}" ]; do
        [ -n "${LIST_IDS[$i]}" ] && { list_selected=$i; return 0; }
        i=$((i + $1))
    done
    return 1
}

list_frame() {
    local head="" room i text dot count notice=$NOTICE empty=$LIST_EMPTY
    # The time ran out, or something was done to an item
    { [ -z "$KEY" ] || [ "$list_stale" = 1 ]; } && list_load
    count=${#LIST_IDS[@]}
    if [ -n "$LIST_CHECK" ] && checking "$LIST_CHECK"; then
        notice=${notice:-Checking...}
        [ "$count" -eq 0 ] && empty="Checking..." notice=""
    fi
    declare -f header >/dev/null && head=$(header)
    printf '\n  %s%s%s\n\n' "$BOLD" "$NAME" "$RESET"
    list_first_row=4
    if [ -n "$head" ]; then
        printf '%s\n\n' "$head"
        i=${head//[!$'\n']/}
        list_first_row=$((6 + ${#i}))
    fi
    # Below the list are an empty line and the notice
    room=$((ROWS - list_first_row - 1))
    [ "$room" -lt 1 ] && room=1
    [ "$list_selected" -lt "$list_top" ] && list_top=$list_selected
    [ "$list_selected" -ge $((list_top + room)) ] && list_top=$((list_selected - room + 1))
    [ "$list_top" -gt $((count - room)) ] && list_top=$((count - room))
    [ "$list_top" -lt 0 ] && list_top=0
    # Show the heading above the first item
    [ "$list_top" -eq 1 ] && [ -z "${LIST_IDS[0]}" ] && [ "$list_selected" -lt "$room" ] && list_top=0

    [ "$count" -eq 0 ] && printf '  %s\n' "${empty:0:$((COLS - 3))}"
    for ((i = list_top; i < count && i < list_top + room; i++)); do
        text=${LIST_TEXTS[$i]:0:$((COLS - 7))}
        if [ -z "${LIST_IDS[$i]}" ]; then
            printf '  %s%s%s\n' "$DIM" "$text" "$RESET"
            continue
        fi
        dot=" "
        [ -n "${LIST_COLOURS[$i]}" ] && dot="${ESC}[38;5;${LIST_COLOURS[$i]}m●${ESC}[39m"
        if [ "$i" -eq "$list_selected" ]; then
            printf '  %s %s %s%*s%s\n' "$REV" "$dot" "$text" $((COLS - 7 - ${#text})) "" "$RESET"
        else
            printf '   %s %s\n' "$dot" "$text"
        fi
    done
    [ -n "$notice" ] && printf '\n  %s%s%s\n' "$BOLD" "${notice:0:$((COLS - 4))}" "$RESET"
}

list_key() {
    local id=${LIST_IDS[$list_selected]} i
    NOTICE=""
    case "$1" in
        Up|k|WheelUp) list_move -1 ;;
        Down|j|WheelDown) list_move 1 ;;
        Home) list_selected=-1; list_move 1 || list_selected=0 ;;
        End) list_selected=${#LIST_IDS[@]}; list_move -1 || list_selected=0 ;;
        Enter)
            [ -n "$id" ] && declare -f on_choose >/dev/null || return
            on_choose "$id"
            list_stale=1
            ;;
        *)
            declare -f on_item >/dev/null || return
            on_item "$1" "$id"
            list_stale=1
            ;;
    esac
}

list_click() {
    local i=$(($2 - list_first_row + list_top))
    [ "$2" -ge "$list_first_row" ] && [ "$i" -lt "${#LIST_IDS[@]}" ] && [ -n "${LIST_IDS[$i]}" ] || return
    # The first click only selects, because choosing may be hard to undo
    if [ "$i" -eq "$list_selected" ]; then list_key Enter; else NOTICE="" list_selected=$i; fi
}

# ---- For what on_choose and on_item do ----------------------------------------

# last_line <text>: shows it instead of the footer
last_line() {
    printf '%s[%d;1H%s[K  %s%s%s' "$ESC" $((ROWS + 2)) "$ESC" "$BOLD" "${1:0:$((COLS - 3))}" "$RESET"
}

# confirm <question>: fails unless it's answered with y
confirm() {
    local answer
    last_line "$1 y/n"
    IFS= read -rsn1 answer
    [ "$answer" = y ] || [ "$answer" = Y ]
}

# ask <question>: sets ANSWER to what is typed. Fails if that is nothing.
ask() {
    ANSWER=""
    last_line "$1 "
    # Clicks would end up in the answer
    printf '%s' "${ESC}[?1000l${ESC}[?25h"
    IFS= read -r ANSWER
    printf '%s' "${ESC}[?1000h${ESC}[?25l"
    # Enter scrolls when it's on the last line
    printf '%s[2J' "$ESC"
    [ -n "$ANSWER" ]
}

# act <text> <command...>: runs a command while showing the text, and shows the error
# if it fails
act() {
    local output
    last_line "$1"
    shift
    output=$("$@" 2>&1 </dev/null) && return
    # The last line tends to be the one that says why
    output=$(printf '%s\n' "$output" | grep . | tail -n 1)
    NOTICE=${output//[[:cntrl:]]/ }
    NOTICE=${NOTICE:-"That didn't work."}
    return 1
}

# in_window <name> <command> <argument...>: closes the menu and runs a command in a new
# window. It needs an argument, because tmux gives a single word to a shell.
in_window() {
    local name
    name=$(plain "$1")
    shift
    tmux new-window -n "$name" "$@"
    exit 0
}

# in_window_wait <name> <command...>: the same, but the window stays until a key is
# pressed, so that you can read what it says
in_window_wait() {
    local name=$1
    shift
    # shellcheck disable=SC2016 # it's for the other bash
    in_window "$name" bash -c '"$@"; printf "\n  Press any key to close."; IFS= read -rsn1 _' bash "$@"
}

# edit_file <file>: closes the menu and opens it in your editor
edit_file() {
    # shellcheck disable=SC2016 # it's for the other shell
    in_window "${1##*/}" sh -c 'exec ${VISUAL:-${EDITOR:-vi}} "$1"' sh "$1"
}

# open_url <url or folder>: opens it on the desktop
open_url() {
    local opener
    for opener in open wslview xdg-open; do
        # On Linux, open can be something else
        [ "$opener" = open ] && [ "$OS" != Darwin ] && continue
        command -v "$opener" >/dev/null 2>&1 || continue
        "$opener" "$1" >/dev/null 2>&1 </dev/null &
        return
    done
    NOTICE="There is no xdg-open to open it with."
}
