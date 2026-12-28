. "$ROOT/lib/system.sh"

NAME="Microphone and camera"
CATEGORY="Hardware"
ABOUT="Names the program that uses your microphone or camera. Hidden while nothing does."
MENU="All programs that listen or watch, and mute the microphone"
MENU_SIZE=60x14
NEEDS="Linux, and pactl to tell which program is listening"

# Prints "<MIC|CAM> <program>" for each one
list_listeners() {
    [ "$OS" = Linux ] || return
    if has pactl; then
        # Recording what comes out of the speakers isn't listening
        {
            LC_ALL=C pactl list short sources
            echo ---
            LC_ALL=C pactl list source-outputs
        } 2>/dev/null | awk '
            /^---$/ { listed = 1; next }
            !listed { if ($2 ~ /\.monitor$/) monitor[$1] = 1; next }
            function finish() { if (open && !(source in monitor) && !corked) print "MIC", (name == "" ? "something" : name) }
            /^Source Output #/ { finish(); open = 1; name = ""; source = ""; corked = 0 }
            $1 == "Source:" { source = $2 }
            $1 == "Corked:" { corked = $2 == "yes" }
            /application\.name = / { name = $0; sub(/.*= "/, "", name); sub(/"$/, "", name) }
            END { finish() }'
    elif cat /proc/asound/card*/pcm*c/sub*/status 2>/dev/null | grep -q RUNNING; then
        echo "MIC something"
    fi
    # Only the programs of your own can be seen without being root
    ls /dev/video* >/dev/null 2>&1 &&
        find /proc/[0-9]*/fd -lname '/dev/video*' 2>/dev/null | cut -d / -f 3 | sort -u | while read -r pid; do
            echo "CAM $(cat "/proc/$pid/comm" 2>/dev/null)"
        done
}

gadget_status() {
    local out
    out=$(cached 5 list_listeners | sort -u | awk '
        { what = $1; $1 = ""; names[what] = names[what] (names[what] == "" ? "" : ",") $0 }
        END { for (what in names) out = out (out == "" ? "" : "  ") "● " what ":" names[what]; print out }')
    [ -n "$out" ] && paint red "$(plain "$out")"
}
