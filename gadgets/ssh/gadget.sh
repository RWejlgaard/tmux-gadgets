. "$ROOT/lib/system.sh"

NAME="SSH connections"
LABEL="SSH:"
CATEGORY="Tmux"
ABOUT="How many panes have a connection to another computer."
MENU="Where each one goes, and go there"
MENU_SIZE=70x18

# Prints "<pane> <host>" for each connection
list_connections() {
    pane_processes | awk '
        {
            program = $3; sub(/.*\//, "", program)
            if (program !~ /^(ssh|mosh-client|autossh|et)$/) next
            host = ""
            for (i = 4; i <= NF; i++) {
                # These options are followed by a value
                if ($i ~ /^-[a-zA-Z0-9]*[bcDEeFIiJLlmOopQRSWw]$/) i++
                else if ($i !~ /^-/) { host = $i; break }
            }
            sub(/^ssh:\/\//, "", host); sub(/^[^@]*@/, "", host)
            if (host != "" && !seen[$1]++) print $1, host
        }'
}

gadget_status() {
    local count
    count=$(list_connections | grep -c .)
    [ "$count" -gt 0 ] && paint green "$count"
}
