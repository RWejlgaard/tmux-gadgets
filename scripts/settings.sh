#!/usr/bin/env bash

# Settings, in a window of their own: a list of all gadgets to turn on and off and
# put in order, and next to it the details and settings of the selected one. Every
# change is saved and shown on the status bar right away.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$ROOT/lib/common.sh"
. "$ROOT/lib/ui.sh"

# Line that the list starts on, and the columns it takes up
FIRST_ROW=4
LIST_WIDTH=30
selected=0
# First gadget in view, for when they don't all fit
top=0
# The selected setting while the right-hand side has the focus, otherwise empty
focus=""
# What's being typed, while editing is 1
editing=0
input=""
message=""

# ---- Data ---------------------------------------------------------------------

load_names() {
    local gadget
    load_gadgets
    names=()
    for gadget in "${GADGETS[@]}"; do
        names+=("$(load_gadget "$gadget"; echo "${NAME:-$gadget}")")
    done
}

# Loads the selected gadget into about, menu, needs and the setting_* arrays. In a
# subshell, because its functions could have the same names as the ones here.
load_details() {
    local line key label kind default
    setting_keys=() setting_labels=() setting_kinds=() setting_defaults=() setting_values=()
    {
        IFS= read -r about
        IFS= read -r menu
        IFS= read -r needs
        while IFS= read -r line; do
            IFS='|' read -r key label kind default <<< "$line"
            IFS= read -r line
            setting_keys+=("$key")
            setting_labels+=("$label")
            setting_kinds+=("$kind")
            setting_defaults+=("$default")
            setting_values+=("$line")
        done
    } < <(
        load_gadget "${GADGETS[$selected]}" || { echo "This gadget doesn't load."; exit; }
        printf '%s\n' "$ABOUT" "$MENU" "$NEEDS"
        for entry in ${SETTINGS[@]+"${SETTINGS[@]}"}; do
            printf '%s\n' "$entry" "$(setting "${entry%%|*}")"
        done
    )
}

refresh_status() {
    local client
    tmux list-clients -F '#{client_name}' | while IFS= read -r client; do
        tmux refresh-client -S -t "$client"
    done
}

save_gadgets() {
    local i
    mkdir -p "$CONFIG_DIR" || return
    {
        echo "# tmux-gadgets, from left to right. Disabled gadgets are commented out."
        echo "# Rewritten by the settings gadget."
        echo
        for ((i = 0; i < ${#GADGETS[@]}; i++)); do
            [ "${ENABLED[$i]}" = 1 ] && echo "${GADGETS[$i]}" || echo "# ${GADGETS[$i]}"
        done
    } > "$CONFIG_DIR/gadgets.conf"
    refresh_status
}

# save_setting <value>: for the setting that has the focus. Defaults aren't
# written, so that they follow the gadget if it changes them.
save_setting() {
    local file="$CONFIG_DIR/settings.conf" key="${GADGETS[$selected]}.${setting_keys[$focus]}" other=""
    mkdir -p "$CONFIG_DIR" || return
    [ -f "$file" ] && other=$(grep -v "^${key/./\\.}=" "$file")
    {
        [ -n "$other" ] && printf '%s\n' "$other"
        [ "$1" != "${setting_defaults[$focus]}" ] && printf '%s=%s\n' "$key" "$1"
    } > "$file"
    load_details
    refresh_status
}

# ---- Drawing ------------------------------------------------------------------

# add_details <style> <text>: adds to the right-hand side, wrapped to its width
add_details() {
    local line
    while IFS= read -r line; do
        details+=("$1$line$RESET")
    done < <(printf '%s\n' "$2" | fold -s -w "$width")
}

draw_details() {
    local gadget=${GADGETS[$selected]} name text now="" i value style
    details=()
    while read -r name _ text; do
        [ "$name" = "$gadget" ] && now=$text
    done 2>/dev/null < "$STATE_DIR/visible"

    add_details "$BOLD" "${names[$selected]}"
    details+=("")
    add_details "" "$about"
    details+=("" "${DIM}On the status bar$RESET")
    if [ "${ENABLED[$selected]}" != 1 ]; then
        add_details "" "Turned off"
    else
        add_details "" "${now:-Nothing to show right now}"
    fi
    if [ "${#setting_keys[@]}" -gt 0 ]; then
        details+=("" "${DIM}Settings$RESET")
        settings_row=$((${#details[@]} + FIRST_ROW))
        for ((i = 0; i < ${#setting_keys[@]}; i++)); do
            style="" value=${setting_values[$i]}
            if [ "$focus" = "$i" ]; then
                style=$REV
                [ "$editing" = 1 ] && value="${input}_"
            fi
            details+=("$(printf '%s%-24s %s %s' "$style" "${setting_labels[$i]}" "$value" "$RESET")")
        done
        [ -n "$message" ] && details+=("$message")
    fi
    if [ -n "$menu" ]; then
        details+=("" "${DIM}Menu$RESET")
        add_details "" "$menu"
    fi
    if [ -n "$needs" ]; then
        details+=("" "${DIM}Needs$RESET")
        add_details "" "$needs"
    fi
}

draw() {
    local rows=$((ROWS - FIRST_ROW + 1)) i g box style more="" width details=()
    [ "$rows" -lt 1 ] && rows=1
    [ "$selected" -lt "$top" ] && top=$selected
    [ "$selected" -ge $((top + rows)) ] && top=$((selected - rows + 1))
    [ "$top" -gt 0 ] && [ $((top + rows)) -gt "${#GADGETS[@]}" ] &&
        top=$((${#GADGETS[@]} > rows ? ${#GADGETS[@]} - rows : 0))

    # Without room for it there's only the list
    width=$((COLS - LIST_WIDTH - 7))
    [ "$width" -gt 70 ] && width=70
    [ "$width" -ge 18 ] && draw_details

    [ "${#GADGETS[@]}" -gt "$rows" ] && more="   $((selected + 1)) of ${#GADGETS[@]}"
    printf '\n  %sGadget settings%s%s%s%s\n\n' "$BOLD" "$RESET" "$DIM" "$more" "$RESET"
    for ((i = 0; i < rows; i++)); do
        g=$((top + i))
        if [ "$g" -lt "${#GADGETS[@]}" ]; then
            style=""
            if [ "${ENABLED[$g]}" = 1 ]; then box="[x]"; else box="[ ]"; style=$DIM; fi
            if [ "$g" -eq "$selected" ]; then
                [ -z "$focus" ] && style=$REV || style=$BOLD
            fi
            printf '  %s %s %-*s%s' "$style" "$box" $((LIST_WIDTH - 5)) "${names[$g]:0:$((LIST_WIDTH - 6))}" "$RESET"
        else
            printf '  %*s' "$LIST_WIDTH" ""
        fi
        [ "${#details[@]}" -gt 0 ] && printf '  %s│%s  %s' "$DIM" "$RESET" "${details[$i]:-}"
        printf '\n'
    done
}

set_footer() {
    if [ "$editing" = 1 ]; then
        FOOTER="enter save   esc cancel"
    elif [ -n "$focus" ]; then
        FOOTER="↑↓ select   enter change   r default   ← back   q close"
    else
        FOOTER="↑↓ select   space on/off   shift+↑↓ or J K move   "
        [ "${#setting_keys[@]}" -gt 0 ] && FOOTER+="→ settings   "
        FOOTER+="r reset   q close"
    fi
}

# ---- Input --------------------------------------------------------------------

select_gadget() {
    [ "$1" -ge 0 ] && [ "$1" -lt "${#GADGETS[@]}" ] || return
    selected=$1 focus=""
    load_details
}

toggle() {
    ENABLED[selected]=$((1 - ENABLED[selected]))
    save_gadgets
}

# Swaps the selected gadget with the one before (-1) or after (1) it
move() {
    local to=$((selected + $1)) gadget enabled name
    [ "$to" -ge 0 ] && [ "$to" -lt "${#GADGETS[@]}" ] || return
    gadget=${GADGETS[$to]} enabled=${ENABLED[$to]} name=${names[$to]}
    GADGETS[to]=${GADGETS[$selected]} ENABLED[to]=${ENABLED[$selected]} names[to]=${names[$selected]}
    GADGETS[selected]=$gadget ENABLED[selected]=$enabled names[selected]=$name
    selected=$to
    save_gadgets
}

reset_gadgets() {
    rm -f "$CONFIG_DIR/gadgets.conf"
    load_names
    select_gadget "$selected"
    refresh_status
}

focus_setting() {
    [ "$1" -ge 0 ] && [ "$1" -lt "${#setting_keys[@]}" ] && focus=$1
}

# Goes to the next choice, or starts typing
change_setting() {
    local choices="${setting_kinds[$focus]}" value=${setting_values[$focus]} rest
    case "$choices" in
        number|text)
            editing=1 GRAB_KEYS=1 input=$value
            ;;
        *)
            rest=",$choices,"
            rest=${rest#*",$value,"}
            [ -z "$rest" ] && rest=$choices
            save_setting "${rest%%,*}"
            ;;
    esac
}

edit_key() {
    case "$1" in
        Enter)
            if [ "${setting_kinds[$focus]}" = number ] && ! [[ "$input" =~ ^[0-9]+$ ]]; then
                message="This has to be a whole number"
                return
            fi
            save_setting "$input"
            editing=0 GRAB_KEYS=0
            ;;
        Escape) editing=0 GRAB_KEYS=0 ;;
        BSpace) input=${input%?} ;;
        Space) input+=" " ;;
        ?) input+=$1 ;;
    esac
}

on_key() {
    message=""
    if [ "$editing" = 1 ]; then
        edit_key "$1"
    elif [ -n "$focus" ]; then
        case "$1" in
            Up|k) focus_setting $((focus - 1)) ;;
            Down|j) focus_setting $((focus + 1)) ;;
            Left|h|Tab) focus="" ;;
            Enter|Space) change_setting ;;
            r) save_setting "${setting_defaults[$focus]}" ;;
        esac
    else
        case "$1" in
            Up|k) select_gadget $((selected - 1)) ;;
            Down|j) select_gadget $((selected + 1)) ;;
            Home) select_gadget 0 ;;
            End) select_gadget $((${#GADGETS[@]} - 1)) ;;
            S-Up|K) move -1 ;;
            S-Down|J) move 1 ;;
            Enter|Space) toggle ;;
            Right|l|Tab) focus_setting 0 ;;
            r) reset_gadgets ;;
        esac
    fi
    set_footer
}

on_click() {
    local row
    [ "$editing" = 1 ] && return
    if [ "$1" -le $((LIST_WIDTH + 2)) ]; then
        row=$(($2 - FIRST_ROW + top))
        [ "$2" -ge "$FIRST_ROW" ] && [ "$row" -lt "${#GADGETS[@]}" ] || return
        select_gadget "$row"
        # On the box
        [ "$1" -le 7 ] && toggle
    elif [ "${#setting_keys[@]}" -gt 0 ]; then
        focus_setting $(($2 - settings_row)) && change_setting
    fi
    set_footer
}

# For the value on the status bar and the size of the window
REFRESH=1
load_names
load_details
set_footer
ui_loop
