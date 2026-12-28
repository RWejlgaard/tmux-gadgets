. "$ROOT/lib/system.sh"

NAME="Reboot needed"
LABEL="REBOOT:"
CATEGORY="System"
ABOUT="Tells when a newer kernel is installed than the one that runs, or when programs still use libraries that an update has replaced."
MENU="Which programs to start again"
MENU_SIZE=70x20
NEEDS="Linux"

# Prints "<programs> <name>" for the programs that use a library that is gone. Without
# being root these are only your own.
list_outdated() {
    local pid
    grep -lsE '/lib[^ ]*/[^ ]*\.so[^ ]* \(deleted\)$' /proc/[0-9]*/maps 2>/dev/null | cut -d / -f 3 |
        while read -r pid; do cat "/proc/$pid/comm" 2>/dev/null; done | sort | uniq -c | sort -rn
}

gadget_status() {
    local count
    [ "$OS" = Linux ] || return
    if needs_reboot; then
        paint red "new kernel"
        return
    fi
    count=$(cached 300 list_outdated | grep -c .)
    if [ "$count" -eq 1 ]; then paint yellow "1 old program"
    elif [ "$count" -gt 1 ]; then paint yellow "$count old programs"; fi
}
