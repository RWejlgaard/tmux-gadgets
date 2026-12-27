#!/usr/bin/env bash

# Prints the gadgets for the status bar. tmux runs this every status-interval.

. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

out="" visible="" foldered=""

# show <name> <text>: adds an item to the status bar
show() {
    # The range makes the gadget clickable, see MouseDown1Status in
    # tmux-gadgets.tmux, and tmux evaluates the condition on every redraw, to
    # highlight the gadget selected with the keyboard (see gadget-select.sh).
    local text selected="#{&&:#{==:#{client_key_table},gadgets},#{==:#{@gadgets-selected},$1}}"
    out+="${out:+ | }#[range=user|$1]#{?$selected,#[reverse],}$2#[noreverse]#[norange]"
    text=$(strip_styles "$2")
    visible+="$1 ${#text} $text"$'\n'
}

# Shows the folder that was read last, unless nothing in it has something to show
finish_folder() {
    [ -n "$contents" ] && show "folder:$folder" "[${label:-…}]"
    foldered+=$contents
    contents=""
}

load_gadgets
folder=0 folder_on=0 label="" contents=""
for ((g = 0; g < ${#GADGETS[@]}; g++)); do
    name=${GADGETS[$g]}
    [ "${INSIDE[$g]}" = 1 ] || finish_folder
    if [[ "$name" = '['* ]]; then
        folder=$((folder + 1)) folder_on=${ENABLED[$g]} label=$(plain "${name#[}")
        continue
    fi
    [ "${ENABLED[$g]}" = 1 ] || continue
    [ "${INSIDE[$g]}" = 1 ] && [ "$folder_on" = 0 ] && continue

    result=$( (load_gadget "$name" && gadget_status) 2>/dev/null)
    result=${result%%$'\n'*}
    [ -z "$result" ] && continue
    if [ "${INSIDE[$g]}" = 1 ]; then
        contents+="folder:$folder $name $result"$'\n'
    else
        show "$name" "$result"
    fi
done
finish_folder

# The settings only show while selecting a gadget with the keyboard
settings="${out:+ | }#[range=user|settings]#{?#{==:#{@gadgets-selected},settings},#[reverse],}SETTINGS#[noreverse]#[norange]"
printf '%s' "$out#{?#{==:#{client_key_table},gadgets},$settings,}"

# save <file> <text>: replaces a file at once, for scripts that are reading it
save() {
    printf '%s' "$2" > "$STATE_DIR/$1.$$" && mv "$STATE_DIR/$1.$$" "$STATE_DIR/$1"
}

mkdir -p "$STATE_DIR" 2>/dev/null || exit
# What's showing and how wide it is, as "<name> <columns> <text>" lines from left to
# right, for gadget-select.sh and the settings
save visible "$visible"
# What's in the folders, as "<folder> <gadget> <text with colours>" lines, for
# gadget-menu.sh and the settings
save foldered "$foldered"
