#!/usr/bin/env bash

# Settings, in a window of their own: a list of the gadgets on the status bar to put in
# order, and next to it the details and settings of the selected one. The gallery has
# the other ones. Every change is saved and shown on the status bar right away.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$ROOT/lib/common.sh"
. "$ROOT/lib/ui.sh"
. "$ROOT/lib/gallery.sh"

# Line that the list starts on, and the columns it takes up
FIRST_ROW=4
LIST_WIDTH=30
# Column of the button that opens the gallery
ADD_X=21
selected=0
# First gadget in view, for when they don't all fit
top=0
# The selected setting while the right-hand side has the focus, otherwise empty
focus=""
# What's being typed, while editing is 1
editing=0
input=""
# 1 while giving a new folder its name, which goes back to the list afterwards
naming=0
message=""

# ---- Data ---------------------------------------------------------------------

is_folder() {
    [[ "$1" = '['* ]]
}

folder_label() {
    local name=${1#[}
    echo "[${name:-…}]"
}

# The ones that aren't in the config are left to the gallery
load_names() {
    local gadget
    load_gadgets
    GADGETS=("${GADGETS[@]:0:$LISTED}") ENABLED=("${ENABLED[@]:0:$LISTED}") INSIDE=("${INSIDE[@]:0:$LISTED}")
    names=()
    for gadget in ${GADGETS[@]+"${GADGETS[@]}"}; do
        if is_folder "$gadget"; then
            names+=("$(folder_label "$gadget")")
            continue
        fi
        names+=("$(load_gadget "$gadget"; echo "${NAME:-$gadget}")")
    done
}

# Loads the selected gadget into about, menu, needs and the setting_* arrays. In a
# subshell, because its functions could have the same names as the ones here.
load_details() {
    local line key label kind default
    setting_keys=() setting_labels=() setting_kinds=() setting_defaults=() setting_values=()
    if [ "${#GADGETS[@]}" -eq 0 ]; then
        about="Press a to choose gadgets." menu="" needs=""
        return
    fi
    if is_folder "${GADGETS[$selected]}"; then
        about="Groups gadgets. Clicking it on the status bar lists the ones inside."
        menu="" needs=""
        setting_keys=(name) setting_labels=("Name (can be empty)") setting_kinds=(text)
        setting_defaults=("") setting_values=("${GADGETS[$selected]#[}")
        return
    fi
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
    local i line in_folder=0
    mkdir -p "$CONFIG_DIR" || return
    {
        echo "# tmux-gadgets, from left to right. Disabled gadgets are commented out, and the"
        echo "# ones between [Name] and [/] are in a folder. Rewritten by the settings gadget."
        echo
        for ((i = 0; i < ${#GADGETS[@]}; i++)); do
            line=${GADGETS[$i]}
            if [ "$in_folder" = 1 ] && [ "${INSIDE[$i]}" = 0 ]; then
                echo "[/]"
                in_folder=0
            fi
            is_folder "$line" && line+="]" in_folder=1
            [ "${ENABLED[$i]}" = 1 ] || line="# $line"
            [ "${INSIDE[$i]}" = 1 ] && line="  $line"
            echo "$line"
        done
        [ "$in_folder" = 1 ] && echo "[/]"
    } > "$CONFIG_DIR/gadgets.conf"
    refresh_status
}

# save_setting <value>: for the setting that has the focus. Defaults aren't
# written, so that they follow the gadget if it changes them.
save_setting() {
    if is_folder "${GADGETS[$selected]}"; then
        rename_folder "$1"
        return
    fi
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
    [ "${#GADGETS[@]}" -eq 0 ] && { add_details "" "$about"; return; }
    while read -r name _ text; do
        [ "$name" = "$gadget" ] && now=$text
    done 2>/dev/null < "$STATE_DIR/visible"
    while read -r _ name text; do
        [ "$name" = "$gadget" ] && now=$(strip_styles "$text")
    done 2>/dev/null < "$STATE_DIR/foldered"
    if is_folder "$gadget"; then
        now=${names[$selected]}
        [ "$(folder_end "$selected")" -eq "$selected" ] && now="Nothing, because it's empty"
    fi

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
    local rows=$((ROWS - FIRST_ROW + 1)) i g box style indent label more="" width details=()
    if [ "$browsing" = 1 ]; then
        draw_gallery
        return
    fi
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
    # The button is at ADD_X, see on_click
    printf '\n  %sGadget settings%s   %s + Add gadgets %s%s%s%s\n\n' "$BOLD" "$RESET" "$REV" "$RESET" "$DIM" "$more" "$RESET"
    for ((i = 0; i < rows; i++)); do
        g=$((top + i))
        if [ "$g" -lt "${#GADGETS[@]}" ]; then
            style=""
            if [ "${ENABLED[$g]}" = 1 ]; then box="[x]"; else box="[ ]"; style=$DIM; fi
            if [ "$g" -eq "$selected" ]; then
                [ -z "$focus" ] && style=$REV || style=$BOLD
            fi
            indent=""
            [ "${INSIDE[$g]}" = 1 ] && indent="   "
            label=${names[$g]:0:$((LIST_WIDTH - 6 - ${#indent}))}
            # printf counts bytes, so pad by hand
            printf '  %s%s %s %s%*s%s' "$indent" "$style" "$box" "$label" \
                $((LIST_WIDTH - 5 - ${#indent} - ${#label})) "" "$RESET"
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
        FOOTER="a add  space on/off   J K move   "
        [ "${#setting_keys[@]}" -gt 0 ] && FOOTER+="→ settings   "
        FOOTER+="n new folder   "
        if is_folder "${GADGETS[$selected]}"; then FOOTER+="x remove folder   "
        elif [ "${#GADGETS[@]}" -gt 0 ]; then FOOTER+="x remove   "; fi
        FOOTER+="r reset   q close"
    fi
}

# ---- Input --------------------------------------------------------------------

select_gadget() {
    [ "$1" -ge 0 ] && [ "$1" -lt "${#GADGETS[@]}" ] || return
    selected=$1 focus=""
    load_details
}

# After the list has changed: the selected one may be gone
reselect() {
    [ "$selected" -ge "${#GADGETS[@]}" ] && selected=$((${#GADGETS[@]} - 1))
    [ "$selected" -lt 0 ] && selected=0
    focus=""
    load_details
}

toggle() {
    [ "${#GADGETS[@]}" -gt 0 ] || return
    ENABLED[selected]=$((1 - ENABLED[selected]))
    save_gadgets
}

# arrange <index>...: puts everything in this order. Indexes that are left out are
# removed.
arrange() {
    local i gadgets=() enabled=() inside=() labels=()
    for i in "$@"; do
        gadgets+=("${GADGETS[$i]}")
        enabled+=("${ENABLED[$i]}")
        inside+=("${INSIDE[$i]}")
        labels+=("${names[$i]}")
    done
    GADGETS=("${gadgets[@]}") ENABLED=("${enabled[@]}") INSIDE=("${inside[@]}") names=("${labels[@]}")
}

# span <from> <to>: the numbers in between, including both
span() {
    local i
    for ((i = $1; i <= $2; i++)); do echo "$i"; done
}

# folder_end <index>: the last gadget in a folder, or the index itself for a gadget
# or an empty folder
folder_end() {
    local end=$1
    if is_folder "${GADGETS[$1]}"; then
        while [ "${INSIDE[$((end + 1))]:-0}" = 1 ]; do end=$((end + 1)); done
    fi
    echo "$end"
}

# Swaps two neighbours, each from their first to their last index. Indexes are
# numbers, so splitting them into words is what's wanted.
swap() {
    # shellcheck disable=SC2046
    arrange $(span 0 $(($1 - 1))) $(span "$3" "$4") $(span "$1" "$2") $(span $(($4 + 1)) $((${#GADGETS[@]} - 1)))
}

# Moves the selection up (-1) or down (1). Gadgets go in and out of folders on the
# way, and folders move with everything in them.
move() {
    [ "${#GADGETS[@]}" -gt 0 ] || return
    local i=$selected last=$((${#GADGETS[@]} - 1)) end other
    end=$(folder_end "$i")
    if [ "$1" -lt 0 ]; then
        [ "$i" -gt 0 ] || return
        other=$((i - 1))
        if is_folder "${GADGETS[$i]}"; then
            # Over a whole folder
            while [ "${INSIDE[$other]}" = 1 ]; do other=$((other - 1)); done
            swap "$other" $((i - 1)) "$i" "$end"
            selected=$other
        elif [ "${INSIDE[$i]}" = 0 ] && { [ "${INSIDE[$other]}" = 1 ] || is_folder "${GADGETS[$other]}"; }; then
            # Into the end of the folder above
            INSIDE[i]=1
        else
            # Out of the folder if that's what is above
            is_folder "${GADGETS[$other]}" && INSIDE[i]=0
            swap "$other" "$other" "$i" "$i"
            selected=$other
        fi
    else
        other=$((end + 1))
        if [ "${INSIDE[$i]}" = 1 ] && [ "${INSIDE[$other]:-0}" = 0 ]; then
            # Out of the end of its folder
            INSIDE[i]=0
        elif [ "$other" -gt "$last" ]; then
            return
        elif is_folder "${GADGETS[$i]}"; then
            last=$(folder_end "$other")
            swap "$i" "$end" "$other" "$last"
            selected=$((i + last - end))
        else
            # Into the start of the folder if that's what is below
            is_folder "${GADGETS[$other]}" && INSIDE[i]=1
            swap "$i" "$i" "$other" "$other"
            selected=$other
        fi
    fi
    save_gadgets
}

# Makes a folder with the selected gadget in it, or an empty one if that already is
# in a folder or is one, and asks for the name
new_folder() {
    local at=$selected new=${#GADGETS[@]}
    if [ "$new" -eq 0 ]; then
        at=0
    elif is_folder "${GADGETS[$at]}" || [ "${INSIDE[$at]}" = 1 ]; then
        while [ "${INSIDE[$((at + 1))]:-0}" = 1 ]; do at=$((at + 1)); done
        at=$((at + 1))
    else
        INSIDE[at]=1
    fi
    GADGETS+=("[") ENABLED+=(1) INSIDE+=(0) names+=("[…]")
    # shellcheck disable=SC2046
    arrange $(span 0 $((at - 1))) "$new" $(span "$at" $((new - 1)))
    select_gadget "$at"
    save_gadgets
    focus_setting 0
    change_setting
    naming=1
}

# take_out <index>: removes it from the list
take_out() {
    # shellcheck disable=SC2046
    arrange $(span 0 $(($1 - 1))) $(span $(($1 + 1)) $((${#GADGETS[@]} - 1)))
}

# add_gadget <gadget> <name>: puts it after the selected one, or at the end of the
# selected folder, and selects it
add_gadget() {
    local new=${#GADGETS[@]} at=0 in_folder=0
    if [ "$new" -gt 0 ]; then
        at=$(($(folder_end "$selected") + 1))
        in_folder=${INSIDE[$selected]}
        is_folder "${GADGETS[$selected]}" && in_folder=1
    fi
    GADGETS+=("$1") ENABLED+=(1) INSIDE+=("$in_folder") names+=("$2")
    # shellcheck disable=SC2046
    arrange $(span 0 $((at - 1))) "$new" $(span "$at" $((new - 1)))
    selected=$at
}

# Its settings stay, for when it's added again
remove_gadget() {
    [ "${#GADGETS[@]}" -gt 0 ] || return
    if is_folder "${GADGETS[$selected]}"; then
        remove_folder
        return
    fi
    take_out "$selected"
    reselect
    save_gadgets
}

# Leaves the gadgets that are in it
remove_folder() {
    local i end
    end=$(folder_end "$selected")
    for ((i = selected + 1; i <= end; i++)); do INSIDE[i]=0; done
    take_out "$selected"
    reselect
    save_gadgets
}

rename_folder() {
    # A folder called / would be the end of one in the config
    local name=$1
    [ "$name" = / ] && name=""
    GADGETS[selected]="[$name"
    names[selected]=$(folder_label "[$name")
    load_details
    save_gadgets
}

reset_gadgets() {
    rm -f "$CONFIG_DIR/gadgets.conf"
    load_names
    reselect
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
            editing=0 GRAB_KEYS=0
            save_setting "$input"
            ;;
        Escape) editing=0 GRAB_KEYS=0 ;;
        BSpace) input=${input%?} ;;
        Space) input+=" " ;;
        ?) input+=$1 ;;
    esac
    [ "$editing" = 0 ] && [ "$naming" = 1 ] && naming=0 focus=""
}

on_key() {
    message=""
    if [ "$browsing" = 1 ]; then
        gallery_key "$1"
    elif [ "$editing" = 1 ]; then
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
            Up|k|WheelUp) select_gadget $((selected - 1)) ;;
            Down|j|WheelDown) select_gadget $((selected + 1)) ;;
            Home) select_gadget 0 ;;
            End) select_gadget $((${#GADGETS[@]} - 1)) ;;
            S-Up|K) move -1 ;;
            S-Down|J) move 1 ;;
            Enter|Space) toggle ;;
            Right|l|Tab) focus_setting 0 ;;
            a) open_gallery ;;
            n) new_folder ;;
            x|Delete) remove_gadget ;;
            r) reset_gadgets ;;
        esac
    fi
    set_footer
}

on_click() {
    local row
    [ "$editing" = 1 ] && return
    if [ "$browsing" = 1 ]; then
        gallery_click "$1" "$2"
    elif [ "$2" -eq 2 ]; then
        [ "$1" -ge "$ADD_X" ] && [ "$1" -lt $((ADD_X + 15)) ] && open_gallery
    elif [ "$1" -le $((LIST_WIDTH + 2)) ]; then
        row=$(($2 - FIRST_ROW + top))
        [ "$2" -ge "$FIRST_ROW" ] && [ "$row" -lt "${#GADGETS[@]}" ] || return
        select_gadget "$row"
        # On the box, which is further in for gadgets in a folder
        [ "$1" -le $((INSIDE[row] == 1 ? 10 : 7)) ] && toggle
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
