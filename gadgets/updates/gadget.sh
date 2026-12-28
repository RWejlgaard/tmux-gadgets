. "$ROOT/lib/system.sh"

NAME="Updates"
LABEL="UPD:"
CATEGORY="System"
ABOUT="How many packages have an update, and whether a new kernel waits for a reboot."
MENU="Which packages, and install them"
MENU_SIZE=76x26
NEEDS="Portage, pacman (with checkupdates from pacman-contrib), apt, dnf, zypper, apk, xbps, Homebrew or Flatpak"
SETTINGS=(
    "every|Check every (hours)|number|6"
    "reboot|Tell when a reboot is needed|on,off|on"
    "warn|Yellow from|number|20"
    "crit|Red from|number|100"
)

# Prints the package managers this system uses
managers() {
    if [ "$OS" = "Darwin" ]; then
        echo macos
    elif has emerge; then echo portage
    elif has pacman; then echo pacman
    elif has apt-get; then echo apt
    elif has dnf; then echo dnf
    elif has zypper; then echo zypper
    elif has apk; then echo apk
    elif has xbps-install; then echo xbps
    fi
    has brew && echo brew
    has flatpak && echo flatpak
}

# Each of these prints "<package> <version>" lines, and fails if it couldn't check.
# None of them changes anything or needs root.

updates_portage() {
    local output
    # It would only wait for the other one, and the answer is about to change
    pgrep -x emerge >/dev/null && return 1
    output=$(nice emerge --pretend --quiet --update --deep --newuse --color=n @world) || return 1
    # [ebuild     U ] app-misc/foo-1.1 [1.0]. N with S is a version next to the old one.
    printf '%s\n' "$output" | awk '/^\[(ebuild|binary)/ {
        flags = substr($0, 8, index($0, "]") - 8)
        if (flags !~ /U|NS/) next
        sub(/^[^]]*\] */, "")
        # Without the slot, as in foo-1.1:0/2
        sub(/:.*/, "", $1)
        name = $1; sub(/-[0-9][^-]*(-r[0-9]+)?$/, "", name)
        version = substr($1, length(name) + 2)
        print name, version
    }'
}

updates_pacman() {
    local output
    if has checkupdates; then
        # 2 is for no updates
        output=$(checkupdates)
        [ $? = 1 ] && return 1
    else
        # Only knows what the last pacman -Sy found
        output=$(pacman -Qu)
    fi
    printf '%s\n' "$output" | awk 'NF >= 4 && !/\[ignored\]/ { print $1, $4 }'
}

updates_apt() {
    local output
    output=$(LC_ALL=C apt list --upgradable) || return 1
    printf '%s\n' "$output" | awk '/upgradable from/ { sub(/\/.*/, "", $1); print $1, $2 }'
}

updates_dnf() {
    local output
    output=$(LC_ALL=C dnf -q check-update)
    # 100 is for updates
    case $? in 0|100) ;; *) return 1 ;; esac
    printf '%s\n' "$output" | awk '
        /^Obsoleting/ { exit }
        NF == 3 && $1 ~ /\./ { sub(/\.[^.]*$/, "", $1); print $1, $2 }'
}

updates_zypper() {
    local output
    output=$(LC_ALL=C zypper --quiet --non-interactive list-updates) || return 1
    printf '%s\n' "$output" | awk -F ' *[|] *' '$1 ~ /^ *v/ { print $3, $5 }'
}

updates_apk() {
    local output
    output=$(apk version -l '<') || return 1
    printf '%s\n' "$output" | awk '$2 == "<" { sub(/-[0-9][^-]*-r[0-9]+$/, "", $1); print $1, $3 }'
}

updates_xbps() {
    local output
    output=$(xbps-install --memory-sync --dry-run --update) || return 1
    printf '%s\n' "$output" | awk '$2 == "update" {
        name = $1; sub(/-[^-]*$/, "", name)
        print name, substr($1, length(name) + 2)
    }'
}

updates_brew() {
    local output
    output=$(HOMEBREW_NO_ENV_HINTS=1 brew outdated --verbose) || return 1
    # git (2.50.0) < 2.51.0, or != for casks
    printf '%s\n' "$output" | awk '$(NF - 1) == "<" || $(NF - 1) == "!=" { print $1, $NF }'
}

updates_flatpak() {
    local output
    output=$(flatpak remote-ls --updates --columns=application,version </dev/null) || return 1
    printf '%s\n' "$output" | awk '$1 ~ /\./ { print $1, $2 }'
}

updates_macos() {
    local output
    output=$(softwareupdate --list 2>&1) || return 1
    printf '%s\n' "$output" | awk '
        /Title: / {
            title = $0; sub(/.*Title: /, "", title); sub(/,.*/, "", title); gsub(/ /, "_", title)
            version = $0
            if (!sub(/.*Version: /, "", version)) version = ""
            sub(/,.*/, "", version)
            print title, version
        }'
}

# list_updates [anything]: prints "<manager> <package> <version>" lines. Fails if none
# of the managers could tell.
list_updates() {
    local manager output failed=1
    for manager in $(managers); do
        output=$("updates_$manager" 2>/dev/null) || continue
        failed=0
        [ -n "$output" ] && printf '%s\n' "$output" | sed "s/^/$manager /"
    done
    return "$failed"
}

# Changes when packages are installed or the list of available ones is refreshed, so
# that the count is right soon after an update
packages_stamp() {
    ls -dlL /var/db/pkg /var/db/repos/gentoo/metadata/timestamp.chk \
        /var/lib/pacman/local /var/lib/pacman/sync \
        /var/lib/dpkg/status /var/lib/apt/lists \
        /usr/lib/sysimage/rpm /var/lib/rpm /lib/apk/db/installed /var/db/xbps \
        /opt/homebrew/var/homebrew/linked /usr/local/var/homebrew/linked \
        /home/linuxbrew/.linuxbrew/var/homebrew/linked /var/lib/flatpak/.changed \
        2>/dev/null | cksum | tr ' ' -
}

updates() {
    cached $(($(setting every) * 3600)) list_updates "$(packages_stamp)"
}

gadget_status() {
    local count out=""
    [ -n "$(managers)" ] || return
    count=$(updates | grep -c .)
    [ "$count" -gt 0 ] && out=$(paint "$(level "$count")" "$count")
    [ "$(setting reboot)" = on ] && needs_reboot && out+="${out:+ }$(paint red REBOOT)"
    [ -n "$out" ] && printf '%s\n' "$out"
}
