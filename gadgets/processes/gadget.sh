. "$ROOT/lib/system.sh"

NAME="Runaway programs"
LABEL="BUSY:"
CATEGORY="System"
ABOUT="Names a program that has kept a processor core busy for minutes."
MENU="Which ones, and stop them"
MENU_SIZE=70x18
SETTINGS=(
    "minutes|After (minutes)|number|5"
    "percent|Busy from (% of a core)|number|80"
)

# Compares how much time each process has used with 30 seconds ago. Prints
# "<process> <percent> <busy since> <name>" for the busy ones.
measure_processes() {
    { ps -A -o pid= -o time= -o comm= 2>/dev/null || ps -o pid,time,comm; } | awk '$1 ~ /^[0-9]+$/' > "$(state_file new).$$"
    {
        cat "$(state_file)" 2>/dev/null
        echo ---
        cat "$(state_file new).$$"
    } | awk -v now="$(date +%s)" -v percent="$(setting percent)" -v state="$(state_file next)" '
        # [days-][hours:]minutes:seconds
        function seconds(t, part, n, i, s, days) {
            if (split(t, part, "-") == 2) { days = part[1]; t = part[2] }
            n = split(t, part, ":"); s = 0
            for (i = 1; i <= n; i++) s = s * 60 + part[i]
            return s + days * 86400
        }
        /^---$/ { listed = 1; next }
        !listed && $1 == "at" { then_ = $2; next }
        !listed { used[$1] = $2; since[$1] = $3; next }
        FNR && listed {
            t = seconds($2); start = "-"
            if (($1 in used) && now > then_) {
                busy = (t - used[$1]) * 100 / (now - then_)
                if (busy >= percent + 0) {
                    start = since[$1] == "-" ? then_ : since[$1]
                    name = $0; sub(/^ *[^ ]+ +[^ ]+ +/, "", name); sub(/.*\//, "", name)
                    printf "%s %.0f %s %s\n", $1, busy, start, name
                }
            }
            if (!printed++) print "at", now > state
            print $1, t, start > state
        }'
    rm -f "$(state_file new).$$"
    mv "$(state_file next)" "$(state_file)"
}

# The ones that have been at it for long enough
list_runaways() {
    cached 30 measure_processes "$(setting percent)" | awk -v now="$(date +%s)" -v minutes="$(setting minutes)" '
        now - $3 >= minutes * 60' | sort -k 2,2nr
}

gadget_status() {
    local percent since name _
    read -r _ percent since name < <(list_runaways)
    [ -z "$name" ] && return
    paint red "$(plain "${name:0:20}") $percent%, $(duration $(($(date +%s) - since)))"
}
