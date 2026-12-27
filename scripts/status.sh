#!/usr/bin/env bash

# Prints the gadgets for the status bar. tmux runs this every status-interval.

. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

out="" visible=""
load_gadgets
for ((g = 0; g < ${#GADGETS[@]}; g++)); do
    [ "${ENABLED[$g]}" = 1 ] || continue
    name=${GADGETS[$g]}
    result=$( (load_gadget "$name" && gadget_status) 2>/dev/null)
    result=${result%%$'\n'*}
    [ -z "$result" ] && continue

    # The range makes the gadget clickable, see MouseDown1Status in
    # tmux-gadgets.tmux, and tmux evaluates the condition on every redraw, to
    # highlight the gadget selected with the keyboard (see gadget-select.sh).
    is_selected="#{&&:#{==:#{client_key_table},gadgets},#{==:#{@gadgets-selected},$name}}"
    out+="${out:+ | }#[range=user|$name]#{?$is_selected,#[reverse],}$result#[noreverse]#[norange]"

    text=$result
    case "$text" in *'#{'*) text=$(tmux display-message -p "$text") ;; esac
    text=$(printf '%s' "$text" | sed 's/#\[[^]]*\]//g')
    visible+="$name ${#text} $text"$'\n'
done

# The settings only show while selecting a gadget with the keyboard
settings="${out:+ | }#[range=user|settings]#{?#{==:#{@gadgets-selected},settings},#[reverse],}SETTINGS#[noreverse]#[norange]"
printf '%s' "$out#{?#{==:#{client_key_table},gadgets},$settings,}"

# Tells gadget-select.sh which gadgets are showing and how wide they are, as
# "<gadget> <columns> <text>" lines from left to right. The settings show the text.
mkdir -p "$STATE_DIR" 2>/dev/null &&
    printf '%s' "$visible" > "$STATE_DIR/visible.$$" &&
    mv "$STATE_DIR/visible.$$" "$STATE_DIR/visible"
