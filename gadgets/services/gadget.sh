. "$ROOT/lib/system.sh"

NAME="Services"
LABEL="FAILED:"
CATEGORY="System"
ABOUT="Services that failed, of the system and your own. Hidden when all is well."
MENU="Their logs, and start them again"
MENU_SIZE=80x20
NEEDS="systemd or OpenRC, or launchd on macOS"

# Prints "<system|user|openrc|launchd> <service>" for each one that failed
list_failed() {
    if has systemctl && [ -d /run/systemd/system ]; then
        systemctl --failed --no-legend --plain 2>/dev/null | awk 'NF { print "system", $1 }'
        systemctl --user --failed --no-legend --plain 2>/dev/null | awk 'NF { print "user", $1 }'
    elif has rc-status; then
        rc-status --nocolor --crashed 2>/dev/null | awk 'NF { print "openrc", $1 }'
    elif [ "$OS" = "Darwin" ]; then
        # The ones of Apple often end with something other than 0
        launchctl list 2>/dev/null | awk 'NR > 1 && $1 == "-" && $2 != 0 && $3 !~ /^(com\.apple|application)\./ { print "launchd", $3 }'
    fi
}

gadget_status() {
    local count
    count=$(cached 30 list_failed | grep -c .)
    [ "$count" -gt 0 ] && paint red "$count"
}
