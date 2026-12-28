NAME="Emerge"
LABEL="EMERGE:"
CATEGORY="System"
ABOUT="Progress of a running emerge on Gentoo. Only shows while something is being merged."
MENU="Time left and recently finished packages"
MENU_SIZE=76x24
NEEDS="Membership of the portage group, and genlop for the time left"

# Progress of a running emerge, e.g. "12/47 rust".
gadget_status() {
    [ -f /etc/gentoo-release ] || return
    local log=/var/log/emerge.log progress
    [ -r "$log" ] || return
    # An emerge that was killed never logs that it stopped
    pgrep -x emerge >/dev/null || return
    # With --jobs several packages build at once: show the last one started
    # that hasn't finished yet.
    progress=$(tail -n 2000 "$log" | awk '
        /: Started emerge on/ || /\*\*\* terminating/ { split("", active) }
        $2 == ">>>" && $3 == "emerge" && $5 == "of" {
            name = $7
            sub(/^.*\//, "", name)
            sub(/-[0-9][^-]*(-r[0-9]+)?$/, "", name)
            active[$7] = ++n
            text[$7] = substr($4, 2) "/" substr($6, 1, length($6) - 1) " " name
        }
        $2 == ":::" && $3 == "completed" { delete active[$8] }
        END {
            for (p in active) if (active[p] > last) { last = active[p]; out = text[p] }
            print out
        }')
    [ -z "$progress" ] && return
    paint yellow "$progress"
}
