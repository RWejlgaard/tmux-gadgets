# Things that several gadgets need to know about the system. A gadget that uses this
# loads it at the top of its gadget.sh:
#   . "$ROOT/lib/system.sh"

has() {
    command -v "$1" >/dev/null 2>&1
}

# with_timeout <seconds> <command...>: macOS has no timeout
with_timeout() {
    local seconds=$1 pid timer result
    shift
    if has timeout; then
        timeout "$seconds" "$@"
        return
    fi
    "$@" &
    pid=$!
    (sleep "$seconds"; kill "$pid") >/dev/null 2>&1 &
    timer=$!
    wait "$pid" 2>/dev/null
    result=$?
    kill "$timer" 2>/dev/null
    return "$result"
}

# root_tool: prints what runs a command as root: sudo or doas, or env for root itself
root_tool() {
    if [ "$(id -u)" = 0 ]; then echo env
    elif has sudo; then echo sudo
    elif has doas; then echo doas
    else echo sudo; fi
}

# ---- Text ---------------------------------------------------------------------

# human <bytes>: a short size, like 2.1M
human() {
    awk -v n="$1" 'BEGIN {
        split("B K M G T P", unit, " ")
        for (i = 1; n >= 1000 && i < 6; i++) n /= 1024
        printf (i > 1 && n < 10) ? "%.1f%s\n" : "%.0f%s\n", n, unit[i]
    }'
}

# duration <seconds>: about how long that is, like 14m, 3h or 2d
duration() {
    if [ "$1" -lt 60 ]; then echo "$1s"
    elif [ "$1" -lt 3600 ]; then echo "$(($1 / 60))m"
    elif [ "$1" -lt 172800 ]; then echo "$(($1 / 3600))h"
    else echo "$(($1 / 86400))d"; fi
}

# long_duration <seconds>: like 2h 10m
long_duration() {
    if [ "$1" -lt 3600 ] || [ "$1" -ge 172800 ]; then duration "$1"
    else echo "$(($1 / 3600))h $(($1 % 3600 / 60))m"; fi
}

# thousands <number>: like 1,204
thousands() {
    local rest=$1 out=""
    while [ "${#rest}" -gt 3 ]; do out=",${rest:$((${#rest} - 3))}$out" rest=${rest:0:$((${#rest} - 3))}; done
    echo "$rest$out"
}

# clock_minutes <hh:mm>: since midnight. Fails if it isn't a time.
clock_minutes() {
    [[ "$1" =~ ^([0-9]{1,2}):([0-9]{2})$ ]] || return 1
    echo $((10#${BASH_REMATCH[1]} * 60 + 10#${BASH_REMATCH[2]}))
}

# day_number <yyyy-mm-dd>: days since 1970, for counting the days between two dates.
# Fails if it isn't a date.
day_number() {
    [[ "$1" =~ ^([0-9]{4})-([0-9]{1,2})-([0-9]{1,2})$ ]] || return 1
    local y=$((10#${BASH_REMATCH[1]})) m=$((10#${BASH_REMATCH[2]})) d=$((10#${BASH_REMATCH[3]}))
    # Years that start in March have the leap day at the end
    [ "$m" -le 2 ] && y=$((y - 1)) m=$((m + 12))
    echo $((365 * y + y / 4 - y / 100 + y / 400 + (153 * (m - 3) + 2) / 5 + d - 719469))
}

# day_text <day number>: like Tue 5 Jan
day_text() {
    if [ "$OS" = Darwin ]; then TZ=UTC LC_ALL=C date -r $(($1 * 86400)) '+%a %e %b'
    else TZ=UTC LC_ALL=C date -d "@$(($1 * 86400))" '+%a %e %b' 2>/dev/null; fi | tr -s ' '
}

# named_words <text>: prints "<name> <tab> <value>" for each word like name=value. A _ in
# the name shows as a space.
named_words() {
    local word name
    words "$1" | while IFS= read -r word; do
        name=${word%%=*}
        [ "$name" != "$word" ] && [ -n "$name" ] && printf '%s\t%s\n' "${name//_/ }" "${word#*=}"
    done
}

# uptime_seconds: how long the computer has been on
uptime_seconds() {
    if [ -r /proc/uptime ]; then awk '{ printf "%d\n", $1 }' /proc/uptime
    # { sec = 1766000000, usec = 0 } ...
    else sysctl -n kern.boottime 2>/dev/null | awk -v now="$(date +%s)" '{ sub(/,/, "", $4); print now - $4 }'; fi
}

# epoch <yyyy-mm-dd> [hh:mm]: in seconds since 1970, in the time zone of this computer
epoch() {
    if [ "$OS" = Darwin ]; then
        date -j -f "%Y-%m-%d %H:%M:%S" "$1 ${2:-00:00}:00" +%s
    else
        date -d "$1 ${2:-00:00}:00" +%s
    fi 2>/dev/null
}

# file_time <file>: when it was changed, in seconds since 1970
file_time() {
    if [ "$OS" = Darwin ]; then stat -L -f %m "$1"; else stat -L -c %Y "$1"; fi 2>/dev/null
}

# expand_path <path>: with a ~ at the start filled in, as in a setting
expand_path() {
    local tilde="~"
    printf '%s\n' "${1/#$tilde/$HOME}"
}

# words <text>: a line for each word, without what a shell would do to a *
words() {
    local -a list=()
    read -ra list <<< "$1"
    [ "${#list[@]}" -gt 0 ] && printf '%s\n' "${list[@]}"
}

# host_list: prints the hosts in the setting with that name that are safe to use in
# commands, a line for each
host_list() {
    local word
    words "$(setting hosts)" | while IFS= read -r word; do
        [[ "$word" =~ ^[A-Za-z0-9][A-Za-z0-9._:@-]*$ ]] && echo "$word"
    done
}

# all_at_once <function> <argument...>: runs it for each argument at the same time, and
# prints the results in order
all_at_once() {
    local run=$1 dir item i=0
    shift
    dir=$(mktemp -d) || return 1
    for item in "$@"; do
        "$run" "$item" > "$dir/$i" &
        i=$((i + 1))
    done
    wait
    for ((i = 0; i < $#; i++)); do cat "$dir/$i"; done
    rm -rf "$dir"
}

# ---- Memory of a gadget -------------------------------------------------------

# state_file [name]: prints a file for the gadget to keep something in
state_file() {
    [ -d "$STATE_DIR/data" ] || mkdir -p "$STATE_DIR/data"
    echo "$STATE_DIR/data/$GADGET${1:+.$1}"
}

# save_state [name]: replaces that file with the input, all at once
save_state() {
    local file
    file=$(state_file "$1")
    cat > "$file.$$" && mv "$file.$$" "$file"
}

# rates <counter> <counter>: how much two counters went up per second since the last
# time. Prints nothing the first time, and the same as before if that was just now.
rates() {
    local now before=0 first=0 second=0 result="" elapsed
    now=$(date +%s)
    { read -r before first second result < "$(state_file rates)"; } 2>/dev/null
    elapsed=$((now - before))
    if [ "$elapsed" -ge 2 ] || [ "$elapsed" -lt 0 ]; then
        # After a long time it says nothing about now, and after a restart they start over
        if [ "$elapsed" -le 120 ] && [ "$elapsed" -gt 0 ] && [ "$1" -ge "$first" ] && [ "$2" -ge "$second" ]; then
            result="$((($1 - first) / elapsed)) $((($2 - second) / elapsed))"
        else
            result=""
        fi
        echo "$now $1 $2 $result" | save_state rates
    fi
    [ -n "$result" ] && echo "$result"
}

# ---- tmux ---------------------------------------------------------------------

# current_pane <format>: something about the active pane, or about the one below it
# while a menu is open
current_pane() {
    local line
    line=$(tmux list-panes -F "#{?#{@gadgets-menu},0,#{?pane_active,2,#{?pane_last,1,0}}} $1" 2>/dev/null |
        sort -rn | head -n 1)
    [ "${line%% *}" = 0 ] && return 1
    printf '%s\n' "${line#* }"
}

# pane_processes: prints "<pane> <pid> <command and arguments>" for the programs in
# panes of tmux
pane_processes() {
    {
        # Not the menu that this may run in
        tmux list-panes -a -F '#{?#{@gadgets-menu},,#{pane_tty} #{pane_id}}'
        echo ---
        # The ps of busybox has no -A
        ps -A -o tty= -o pid= -o args= 2>/dev/null || ps -o tty,pid,args
    } 2>/dev/null | awk '
        /^---$/ { listed = 1; next }
        !listed { sub(/^\/dev\//, "", $1); pane[$1] = $2; next }
        $1 in pane { id = pane[$1]; $1 = ""; print id $0 }'
}

# go_to <pane or window>: shows it, and closes the menu
go_to() {
    tmux switch-client -t "$1"
    exit 0
}

# last_activity: when a key was pressed in tmux for the last time, in seconds since 1970
last_activity() {
    tmux list-clients -F '#{client_activity}' 2>/dev/null | sort -n | tail -n 1
}

# open_window_in <folder>: closes the menu
open_window_in() {
    tmux new-window -c "$1"
    exit 0
}

# notify <text>: on the status bar of every client, and on the desktop if it has a way
notify() {
    local client text
    text=$(plain "$1")
    tmux list-clients -F '#{client_name}' 2>/dev/null | while IFS= read -r client; do
        tmux display-message -c "$client" -d 5000 "$text"
    done
    if [ "$OS" = Darwin ]; then
        osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "tmux"' -e 'end run' "$1"
    elif has notify-send; then
        notify-send tmux "$1"
    fi >/dev/null 2>&1 &
}

# ---- Git ----------------------------------------------------------------------

# find_repos: prints the folders of the git repositories in the setting "folders", up to
# the setting "depth" deep
find_repos() {
    local folder path
    words "$(setting folders)" | while IFS= read -r folder; do
        # Folders with a dot are for programs, apart from .git itself
        find "$(expand_path "$folder")" -maxdepth $(($(setting depth) + 1)) \
            \( -name .git -print -prune \) -o \( -name '.?*' -prune \) -o \( -name node_modules -prune \) 2>/dev/null
    done | sort -u | while IFS= read -r path; do
        printf '%s\n' "${path%/.git}"
    done
}

# my_commits <git log argument...>: in all of those repositories
my_commits() {
    local repo email
    find_repos | while IFS= read -r repo; do
        email=$(git -C "$repo" config user.email 2>/dev/null)
        [ -n "$email" ] &&
            git -C "$repo" log --all --no-merges --fixed-strings --author="<$email>" "$@" 2>/dev/null </dev/null
    done
}

# ---- The computer -------------------------------------------------------------

# list_ports: prints "<port> <pid> <address> <program>" for each listening TCP port, by
# number. The pid is - for programs of others, and the address can also be everyone or
# this_computer.
list_ports() {
    if [ "$OS" != "Darwin" ] && has ss; then
        ss -Htlnp 2>/dev/null | awk '{
            port = $4; sub(/.*:/, "", port)
            address = $4; sub(/:[^:]*$/, "", address); sub(/%.*/, "", address)
            pid = "-"; name = "-"
            if (match($0, /\(\("[^"]*"/)) name = substr($0, RSTART + 3, RLENGTH - 4)
            if (match($0, /pid=[0-9]+/)) pid = substr($0, RSTART + 4, RLENGTH - 4)
            print port, pid, address, name
        }'
    elif has lsof; then
        # A line per field: p is the process, c its name, and n an address
        lsof -nP -iTCP -sTCP:LISTEN -Fpcn 2>/dev/null | awk '
            /^p/ { pid = substr($0, 2) }
            /^c/ { name = substr($0, 2) }
            /^n/ {
                port = $0; sub(/.*:/, "", port)
                address = substr($0, 2); sub(/:[^:]*$/, "", address)
                print port, pid, address, name
            }'
    fi | sort -n | awk '
        $1 !~ /^[0-9]+$/ { next }
        {
            if ($3 ~ /^(0\.0\.0\.0|\*|\[::\])$/) $3 = "everyone"
            if ($3 ~ /^(127\.|\[::1\]|\[::ffff:127\.)/) $3 = "this_computer"
        }
        # Often the same on IPv4 and IPv6
        !seen[$1 " " $2 " " $3]++'
}

# Whether the running kernel was replaced by a newer one
needs_reboot() {
    local running modules=/lib/modules newest
    [ "$OS" = Linux ] || return 1
    # Debian and Ubuntu
    [ -e /run/reboot-required ] && return 0
    # In a container the kernel is that of the host
    [ -n "$(ls "$modules" 2>/dev/null)" ] || return 1
    running=$(uname -r)
    # Arch removes the old one
    [ -d "$modules/$running" ] || return 0
    # Of the same kind, since a system can have others next to it, such as an LTS kernel
    newest=$(ls "$modules" | awk -v running="$running" '
        function kind(s) { gsub(/[0-9.]+/, "", s); return s }
        kind($0) == kind(running)' | sort -V 2>/dev/null | tail -n 1)
    [ -n "$newest" ] && [ "$newest" != "$running" ] && [ "$modules/$newest" -nt "/proc/1" ]
}
