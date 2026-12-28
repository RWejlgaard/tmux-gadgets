# Installs all updates, in a window of its own. The package managers ask before they do
# anything.

as_root() {
    if [ "$(id -u)" = 0 ]; then "$@"
    elif has sudo; then sudo "$@"
    elif has doas; then doas "$@"
    else echo "This needs sudo or doas."; return 1
    fi
}

for manager in $(managers); do
    printf '\n%s%s%s\n\n' "$BOLD" "$manager" "$RESET"
    case "$manager" in
        portage) as_root emerge --ask --verbose --update --deep --newuse @world ;;
        pacman) as_root pacman -Syu ;;
        apt) as_root apt update && as_root apt upgrade ;;
        dnf) as_root dnf upgrade ;;
        zypper)
            # The rolling one has to be updated as a whole
            if grep -qi tumbleweed /etc/os-release; then as_root zypper dup; else as_root zypper update; fi
            ;;
        apk) as_root apk update && as_root apk upgrade --interactive ;;
        xbps) as_root xbps-install -Su ;;
        brew)
            brew outdated
            read -p "Upgrade these? [y/N] " answer
            [ "$answer" = y ] && brew upgrade
            ;;
        flatpak) flatpak update ;;
        macos) open "x-apple.systempreferences:com.apple.Software-Update-Settings.extension" ;;
    esac
done
recheck $(($(setting every) * 3600)) list_updates "$(packages_stamp)"
