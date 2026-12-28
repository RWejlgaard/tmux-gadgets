# Drawing and input for menus.

ESC=$'\e'
RESET="${ESC}[0m"
BOLD="${ESC}[1m"
REV="${ESC}[7m"
DIM="${ESC}[2m"

# Text on the last line, and seconds between redraws
FOOTER="q close"
REFRESH=2
# Set to 1 to have on_key receive q and Escape, instead of them closing the menu
GRAB_KEYS=0

# Reads a key. Sets KEY to the character or to Up, Down, Left, Right, S-Up, S-Down,
# Home, End, Delete, Enter, Space, Tab, BSpace, Escape, WheelUp, WheelDown, Click (with
# CLICK_X and CLICK_Y, counted from 1), or nothing if the time ran out. Fails when the input ends.
read_key() {
    local char sequence="" wait=0.1 started=$SECONDS
    # The rest of a sequence arrives at once, but bash 3.2 can only wait for whole
    # seconds
    [ "${BASH_VERSINFO[0]}" -lt 4 ] && wait=1
    KEY=""
    IFS= read -rsn1 -t "$REFRESH" char || {
        # Above 128 is a timeout. bash 3.2 returns 1 for that and for the end of the
        # input, but only a timeout takes any time.
        [ $? -gt 128 ] || [ "$SECONDS" -gt "$started" ]
        return
    }
    case "$char" in
        '') KEY=Enter ;;
        ' ') KEY=Space ;;
        $'\t') KEY=Tab ;;
        $'\x7f'|$'\b') KEY=BSpace ;;
        "$ESC")
            while IFS= read -rsn1 -t "$wait" char; do
                sequence+=$char
                case "$char" in '['|'O'|'<'|';'|[0-9]) ;; *) break ;; esac
            done
            case "$sequence" in
                '') KEY=Escape ;;
                '[A'|OA) KEY=Up ;;
                '[B'|OB) KEY=Down ;;
                '[C'|OC) KEY=Right ;;
                '[D'|OD) KEY=Left ;;
                '[H'|OH|'[1~') KEY=Home ;;
                '[F'|OF|'[4~') KEY=End ;;
                '[3~') KEY=Delete ;;
                '[1;2A') KEY=S-Up ;;
                '[1;2B') KEY=S-Down ;;
                '[<64;'*M) KEY=WheelUp ;;
                '[<65;'*M) KEY=WheelDown ;;
                '[<0;'*M)
                    sequence=${sequence#'[<0;'} sequence=${sequence%M}
                    KEY=Click CLICK_X=${sequence%;*} CLICK_Y=${sequence#*;}
                    ;;
            esac
            ;;
        *) KEY=$char ;;
    esac
    return 0
}

# Sets ROWS and COLS to the room there is for draw
ui_size() {
    local size
    size=$(stty size 2>/dev/null)
    ROWS=${size% *} COLS=${size#* }
    [ "${ROWS:-0}" -gt 0 ] || ROWS=24
    [ "${COLS:-0}" -gt 0 ] || COLS=74
    # Below it are an empty line and the footer
    ROWS=$((ROWS - 2))
}

# ui_loop [draw] [on_key] [on_click]: runs a menu until it's closed with q or
# Escape. Calls these functions, or the ones named:
#   draw             prints the contents, and is called again every REFRESH seconds
#   on_key <key>     optional, see read_key for the names of the keys
#   on_click <x> <y> optional, column and row counted from 1
# TMP is a folder that is removed afterwards.
ui_loop() {
    local draw=${1:-draw} on_key=${2:-on_key} on_click=${3:-on_click} line
    TMP=$(mktemp -d) || exit 1
    trap 'printf "%s" "${ESC}[?1006l${ESC}[?1000l${ESC}[?25h"; rm -rf "$TMP"' EXIT
    # Hide the cursor and report mouse clicks
    printf '%s' "${ESC}[?25l${ESC}[?1000h${ESC}[?1006h"
    while true; do
        ui_size
        "$draw" > "$TMP/frame"
        # Overwrites the previous frame rather than clearing it, which would flicker
        printf '%s' "${ESC}[H"
        head -n "$ROWS" "$TMP/frame" | while IFS= read -r line; do
            printf '%s%s[K\n' "$line" "$ESC"
        done
        printf '%s[J%s[%d;1H  %s%s%s' "$ESC" "$ESC" $((ROWS + 2)) "$DIM" "${FOOTER:0:$((COLS - 3))}" "$RESET"

        read_key || exit 0
        case "$KEY" in
            '') ;;
            Click) declare -f "$on_click" >/dev/null && "$on_click" "$CLICK_X" "$CLICK_Y" ;;
            q|Escape)
                [ "$GRAB_KEYS" = 1 ] || exit 0
                "$on_key" "$KEY"
                ;;
            *) declare -f "$on_key" >/dev/null && "$on_key" "$KEY" ;;
        esac
    done
}
