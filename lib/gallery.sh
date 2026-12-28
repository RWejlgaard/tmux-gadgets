# The gallery: all gadgets there are, with an example of what each looks like. Part of
# the settings, which show it instead of their own list while "browsing" is 1.

# The order of the categories. A gadget says which one it's in with CATEGORY.
CATEGORIES=(System Hardware Network Tmux Development Media Time Other Fun)

GALLERY_LIST_WIDTH=28
GALLERY_FIRST_ROW=6

browsing=0
# Everything there is, sorted by name
all_ids=() all_names=() all_categories=() all_text=()
# The tabs, and which one is open
tabs=() tab=0 tab_starts=()
search=""
# Indexes of what is in the tab and matches the search
found=()
gallery_selected=0 gallery_top=0
# The lines on the right, what they were made for, and the first one in view
preview=() preview_of="" preview_top=0

# ---- Styles -------------------------------------------------------------------

# colour_code <colour of tmux> <3 for text or 4 for background>: sets CODE
colour_code() {
    local names=" black red green yellow blue magenta cyan white " before
    case "$1" in
        colour[0-9]*|color[0-9]*) CODE="${2}8;5;${1##*r}" ;;
        '#'??????) CODE="${2}8;2;$((16#${1:1:2}));$((16#${1:3:2}));$((16#${1:5:2}))" ;;
        bright*)
            before=${names%% "${1#bright}" *}
            before=${before//[! ]/}
            CODE="$(($2 + 6))${#before}"
            ;;
        *)
            CODE="${2}9"
            case "$names" in *" $1 "*) before=${names%% "$1" *} before=${before//[! ]/} CODE="$2${#before}" ;; esac
            ;;
    esac
}

# style_codes <style of tmux>: sets CODES to the escape sequence for it. BASE is the one
# for the default.
style_codes() {
    local part rest="$1," codes="" base=""
    while [ -n "$rest" ]; do
        part=${rest%%,*} rest=${rest#*,}
        case "$part" in
            fg=default|bg=default)
                colour_code default "$([ "${part:0:1}" = f ] && echo 3 || echo 4)"
                codes+=";$CODE" base=$BASE
                ;;
            fg=*) colour_code "${part#fg=}" 3; codes+=";$CODE" ;;
            bg=*) colour_code "${part#bg=}" 4; codes+=";$CODE" ;;
            bold) codes+=";1" ;;
            dim) codes+=";2" ;;
            reverse) codes+=";7" ;;
            nobold|nodim) codes+=";22" ;;
            noreverse) codes+=";27" ;;
            default|none) codes+=";0" base=$BASE ;;
        esac
    done
    CODES=""
    [ -n "$codes" ] && CODES="${ESC}[${codes#;}m$base"
}

# render <text with styles of tmux> <columns>: sets RENDERED to the text with escape
# sequences, filled up or cut off to be this wide
render() {
    local rest=$1 room=$2 text style
    RENDERED=$BASE
    while [ -n "$rest" ]; do
        case "$rest" in
            *'#['*']'*) text=${rest%%'#['*} rest=${rest#*'#['} style=${rest%%]*} rest=${rest#*]} ;;
            *) text=$rest rest="" style="" ;;
        esac
        text=${text:0:$room}
        room=$((room - ${#text}))
        RENDERED+=$text
        [ -n "$style" ] && style_codes "$style" && RENDERED+=$CODES
    done
    printf -v text '%*s' "$room" ""
    RENDERED+="$RESET$BASE$text$RESET"
}

# visible_width <text with styles>: sets WIDTH
visible_width() {
    local rest=$1 text
    WIDTH=0
    while :; do
        case "$rest" in
            *'#['*']'*) text=${rest%%'#['*} rest=${rest#*'#['} rest=${rest#*]} WIDTH=$((WIDTH + ${#text})) ;;
            *) WIDTH=$((WIDTH + ${#rest})); return ;;
        esac
    done
}

# ---- Data ---------------------------------------------------------------------

# Prints "<name> <tab> <gadget> <tab> <category> <tab> <description>" for each gadget
list_gadgets() (
    load_gadgets
    for id in "${GADGETS[@]}"; do
        is_folder "$id" && continue
        # In a subshell, because of what gadgets leave behind
        (
            load_gadget "$id" >/dev/null 2>&1
            [[ " ${CATEGORIES[*]} " = *" $CATEGORY "* ]] || CATEGORY=Other
            printf '%s\t%s\t%s\t%s\n' "${NAME:-$id}" "$id" "$CATEGORY" "$ABOUT $MENU"
        )
    done
)

open_gallery() {
    local id name category text used=" " line
    browsing=1 GRAB_KEYS=1 search="" tab=0
    all_ids=() all_names=() all_categories=() all_text=()
    while IFS=$'\t' read -r name id category text; do
        all_ids+=("$id") all_names+=("$name") all_categories+=("$category")
        all_text+=("$name $id $category $text")
        used+="$category "
    done < <(list_gadgets | sort -f)
    tabs=(All "Turned on")
    for line in "${CATEGORIES[@]}"; do
        case "$used" in *" $line "*) tabs+=("$line") ;; esac
    done
    # What the colours of the status bar are
    BAR_STYLE=$(tmux display-message -p '#{E:status-style}' 2>/dev/null)
    preview_of=""
    find_gadgets
}

close_gallery() {
    browsing=0 GRAB_KEYS=0
    load_details
}

# on_bar <id>: whether it's turned on. Sets BAR_INDEX to its place if it's in the list
# of the settings, on or off.
on_bar() {
    BAR_INDEX=""
    local i
    for ((i = 0; i < ${#GADGETS[@]}; i++)); do
        [ "${GADGETS[$i]}" = "$1" ] || continue
        BAR_INDEX=$i
        [ "${ENABLED[$i]}" = 1 ]
        return
    done
    return 1
}

# Fills found. The ones with a match in their name go first.
find_gadgets() {
    local i word in_name in_text by_text=() words=()
    read -ra words <<< "$search"
    found=()
    shopt -s nocasematch
    for ((i = 0; i < ${#all_ids[@]}; i++)); do
        case "$tab" in
            0) ;;
            1) on_bar "${all_ids[$i]}" || continue ;;
            *) [ "${all_categories[$i]}" = "${tabs[$tab]}" ] || continue ;;
        esac
        in_name=1 in_text=1
        for word in ${words[@]+"${words[@]}"}; do
            [[ "${all_names[$i]} ${all_ids[$i]}" = *"$word"* ]] || in_name=0
            [[ "${all_text[$i]}" = *"$word"* ]] || in_text=0
        done
        if [ "$in_name" = 1 ]; then found+=("$i")
        elif [ "$in_text" = 1 ]; then by_text+=("$i"); fi
    done
    shopt -u nocasematch
    found+=(${by_text[@]+"${by_text[@]}"})
    gallery_selected=0 gallery_top=0
}

# ---- The example --------------------------------------------------------------

# add_wrapped <style> <text> <columns>: adds to the preview
add_wrapped() {
    local line
    while IFS= read -r line; do
        preview+=("$1$line$RESET")
    done < <(printf '%s\n' "$2" | fold -s -w "$3")
}

# load_preview <index> <columns>: an example.txt has what the gadget prints on the first
# line, then an empty line, and then what is in its menu
load_preview() {
    local id=${all_ids[$1]} width=$2 label about menu needs size kind example bar="" lines=() line inner side
    [ "$preview_of" = "$id $width" ] && return
    preview_of="$id $width" preview=() preview_top=0 BASE=""
    {
        IFS= read -r label; IFS= read -r about; IFS= read -r menu; IFS= read -r needs
        IFS= read -r size; IFS= read -r kind; IFS= read -r example
    } < <(
        load_gadget "$id" >/dev/null 2>&1
        kind=menu
        [ -f "$GADGET_DIR/open.sh" ] && kind=open
        printf '%s\n' "$(plain "$(setting label)")" "$ABOUT" "$MENU" "$NEEDS" "$MENU_SIZE" "$kind" "$GADGET_DIR/example.txt"
    )
    if [ -r "$example" ]; then
        {
            IFS= read -r bar
            IFS= read -r line
            while IFS= read -r line || [ -n "$line" ]; do lines+=("$line"); done
        } < "$example"
    fi

    preview+=("$BOLD${all_names[$1]}$RESET   $DIM${all_categories[$1]}$RESET" "")
    add_wrapped "" "$about" "$((width > 76 ? 76 : width))"
    if [ -n "$needs" ]; then
        add_wrapped "$DIM" "Needs: $needs" "$((width > 76 ? 76 : width))"
    fi
    preview+=("" "${DIM}On the status bar$RESET" "")
    if [ -n "$bar" ]; then
        bar=" ${label:+$label }$bar "
        style_codes "$BAR_STYLE"
        BASE=$CODES
        visible_width "$bar"
        render "$bar" "$((WIDTH > width ? width : WIDTH))"
        BASE=""
        preview+=("$RENDERED")
    else
        preview+=("There is no example of this one.")
    fi
    [ -n "$menu" ] || return
    preview+=("" "${DIM}When you click it$RESET")
    add_wrapped "" "$menu" "$width"
    [ "${#lines[@]}" -gt 0 ] || return

    # Its border, and a menu made by tmux has a title in that
    preview+=("")
    line="" inner=$((${size%x*} - 2))
    if [ "$kind" = open ]; then
        inner=0
        for line in "${lines[@]}"; do
            visible_width "$line"
            [ "$WIDTH" -gt "$inner" ] && inner=$WIDTH
        done
        line=${lines[0]} lines=("${lines[@]:1}")
    fi
    [ "$inner" -gt $((width - 2)) ] && inner=$((width - 2))
    printf -v side '%*s' "$inner" ""
    side=${side// /─}
    if [ -n "$line" ]; then
        line=" ${line:0:$((inner - 2))} "
        kind=$(((inner - ${#line}) / 2))
        preview+=("┌${side:0:$kind}$line${side:0:$((inner - ${#line} - kind))}┐")
    else
        preview+=("┌${side}┐")
    fi
    for line in "${lines[@]}"; do
        if [ "$line" = --- ]; then
            preview+=("├${side}┤")
        else
            render "$line" "$inner"
            preview+=("│${RENDERED}│")
        fi
    done
    preview+=("└${side}┘")
}

# ---- Drawing ------------------------------------------------------------------

draw_tabs() {
    local i column=3 total=0 name
    tab_starts=()
    for name in "${tabs[@]}"; do total=$((total + ${#name} + 3)); done
    printf '  '
    if [ "$total" -gt $((COLS - 3)) ]; then
        printf '%s‹%s %s %s %s›%s\n' "$DIM" "$RESET$REV" "${tabs[$tab]}" "$RESET" "$DIM" "$RESET"
        return
    fi
    for ((i = 0; i < ${#tabs[@]}; i++)); do
        tab_starts+=("$column")
        column=$((column + ${#tabs[$i]} + 3))
        [ "$i" -eq "$tab" ] && printf '%s' "$REV" || printf '%s' "$DIM"
        printf ' %s %s ' "${tabs[$i]}" "$RESET"
    done
    printf '\n'
}

draw_gallery() {
    local rows=$((ROWS - GALLERY_FIRST_ROW + 1)) i g box style name count=${#found[@]} width bottom hint="" place=""
    [ "$rows" -lt 1 ] && rows=1
    [ "$gallery_selected" -lt "$gallery_top" ] && gallery_top=$gallery_selected
    [ "$gallery_selected" -ge $((gallery_top + rows)) ] && gallery_top=$((gallery_selected - rows + 1))

    width=$((COLS - GALLERY_LIST_WIDTH - 7))
    if [ "$count" -eq 0 ] || [ "$width" -lt 20 ]; then
        preview=() preview_of=""
    else
        load_preview "${found[$gallery_selected]}" "$width"
    fi
    bottom=$((${#preview[@]} - rows))
    [ "$preview_top" -gt "$bottom" ] && preview_top=$bottom
    [ "$preview_top" -lt 0 ] && preview_top=0
    FOOTER="esc back   ↑↓ select   ←→ category   enter add/remove"
    [ "$bottom" -gt 0 ] && FOOTER+="   shift+↑↓ scroll example"

    [ -z "$search" ] && hint="$DIM  just start typing$RESET"
    if [ "${#GADGETS[@]}" -gt 0 ]; then
        place="after ${names[$selected]}"
        is_folder "${GADGETS[$selected]}" && place="in ${names[$selected]}"
        place="   new ones go $place"
    fi
    printf '\n  %sAdd gadgets%s   %s%s of %s%s%s\n' "$BOLD" "$RESET" "$DIM" "$count" "${#all_ids[@]}" "$place" "$RESET"
    draw_tabs
    printf '  %sSearch:%s %s_%s\n\n' "$DIM" "$RESET" "$search" "$hint"
    for ((i = 0; i < rows; i++)); do
        g=$((gallery_top + i))
        if [ "$g" -lt "$count" ]; then
            name=${all_names[${found[$g]}]:0:$((GALLERY_LIST_WIDTH - 6))}
            on_bar "${all_ids[${found[$g]}]}" && box="[x]" || box="[ ]"
            style=""
            [ "$g" -eq "$gallery_selected" ] && style=$REV
            printf '  %s %s %s%*s%s' "$style" "$box" "$name" $((GALLERY_LIST_WIDTH - 5 - ${#name})) "" "$RESET"
        elif [ "$g" -eq 0 ]; then
            printf '  %-*s' "$GALLERY_LIST_WIDTH" "Nothing found"
        else
            printf '  %*s' "$GALLERY_LIST_WIDTH" ""
        fi
        printf '  %s│%s  %s\n' "$DIM" "$RESET" "${preview[$((preview_top + i))]:-}"
    done
}

# ---- Input --------------------------------------------------------------------

gallery_select() {
    [ "$1" -ge 0 ] && [ "$1" -lt "${#found[@]}" ] && gallery_selected=$1
}

open_tab() {
    tab=$((($1 + ${#tabs[@]}) % ${#tabs[@]}))
    find_gadgets
}

# Adds the selected gadget, or removes it if it's on the status bar. A new one goes where
# the selection is in the settings, and is selected there afterwards, so the next one goes
# after it.
gallery_toggle() {
    local index=${found[$gallery_selected]} on=""
    [ -n "$index" ] || return
    on_bar "${all_ids[$index]}" && on=1
    if [ -z "$on" ] && [ "$BAR_INDEX" = "$selected" ]; then
        # It's off, and already in the right place
        ENABLED[selected]=1
    else
        if [ -n "$BAR_INDEX" ]; then
            take_out "$BAR_INDEX"
            # Stay in the same place
            [ "$BAR_INDEX" -le "$selected" ] && [ "$selected" -gt 0 ] && selected=$((selected - 1))
        fi
        [ -n "$on" ] || add_gadget "${all_ids[$index]}" "${all_names[$index]}"
    fi
    save_gadgets
}

gallery_key() {
    case "$1" in
        Escape) if [ -n "$search" ]; then search=""; find_gadgets; else close_gallery; fi ;;
        Up|WheelUp) gallery_select $((gallery_selected - 1)) ;;
        Down|WheelDown) gallery_select $((gallery_selected + 1)) ;;
        Home) gallery_select 0 ;;
        End) gallery_select $((${#found[@]} - 1)) ;;
        S-Up) preview_top=$((preview_top - 3)) ;;
        S-Down) preview_top=$((preview_top + 3)) ;;
        Left) open_tab $((tab - 1)) ;;
        Right|Tab) open_tab $((tab + 1)) ;;
        Enter) gallery_toggle ;;
        BSpace) search=${search%?}; find_gadgets ;;
        Space) search+=" " ;;
        ?) search+=$1; find_gadgets ;;
    esac
}

gallery_click() {
    local i row=$(($2 - GALLERY_FIRST_ROW + gallery_top))
    if [ "$2" -eq 3 ]; then
        for ((i = ${#tab_starts[@]} - 1; i >= 0; i--)); do
            [ "$1" -ge "${tab_starts[$i]}" ] && { open_tab "$i"; return; }
        done
    elif [ "$2" -ge "$GALLERY_FIRST_ROW" ] && [ "$1" -le $((GALLERY_LIST_WIDTH + 2)) ] && [ "$row" -lt "${#found[@]}" ]; then
        gallery_select "$row"
        # On the box
        [ "$1" -le 7 ] && gallery_toggle
    fi
}
