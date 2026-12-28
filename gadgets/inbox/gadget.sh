. "$ROOT/lib/system.sh"

NAME="Inbox"
LABEL="MAIL:"
CATEGORY="Other"
ABOUT="Unread messages in the mail that is on this computer."
MENU="Who they're from and what about"
MENU_SIZE=84x20
NEEDS="notmuch, mu, or mail in Maildir folders"
SETTINGS=(
    "source|Where to look|auto,notmuch,mu,maildir|auto"
    "folder|Folder, for maildir|text|~/Maildir"
    "query|Only what matches, for notmuch and mu|text|"
)

mail_source() {
    local source
    source=$(setting source)
    if [ "$source" != auto ]; then echo "$source"
    elif has notmuch && notmuch config get database.path >/dev/null 2>&1; then echo notmuch
    elif has mu && mu info >/dev/null 2>&1; then echo mu
    else echo maildir; fi
}

# The files of unread messages. The ones in new haven't been seen by any program, and
# the ones that were read have an S at the end of their name.
unread_files() {
    find "$(expand_path "$(setting folder)")" -type f \( -path '*/new/*' -o -path '*/cur/*' ! -name '*:2,*S*' \) \
        ! -path '*[Tt]rash*' ! -path '*[Ss]pam*' ! -path '*[Jj]unk*' ! -path '*[Dd]rafts*' ! -name '*:2,*T*' 2>/dev/null
}

count_unread() {
    local query
    query=$(setting query)
    case "$(mail_source)" in
        notmuch) notmuch count -- "tag:unread${query:+ and ($query)}" ;;
        mu) mu find --nocolor --fields i "flag:unread and not flag:trashed${query:+ and ($query)}" | grep -c . ;;
        *) unread_files | grep -c . ;;
    esac
    return 0
}

gadget_status() {
    local count
    count=$(cached 30 count_unread "$(setting source)" "$(setting folder)" "$(setting query)")
    [ "${count:-0}" -gt 0 ] && paint yellow "$count"
}
