. "$ROOT/lib/system.sh"

NAME="Syncthing"
LABEL="SYNC:"
CATEGORY="Network"
ABOUT="Files that Syncthing is still syncing, and files that were changed in two places."
MENU="The conflicts, and go to them"
MENU_SIZE=84x20
NEEDS="Syncthing, and curl"

sync_config() {
    local file
    for file in "${XDG_STATE_HOME:-$HOME/.local/state}/syncthing/config.xml" \
        "$HOME/.local/state/syncthing/config.xml" "$HOME/.config/syncthing/config.xml" \
        "$HOME/Library/Application Support/Syncthing/config.xml"; do
        [ -r "$file" ] && { echo "$file"; return; }
    done
    return 1
}

# Prints "<percentage> <bytes left>", or - if Syncthing isn't running
ask_syncthing() {
    local config key address scheme=http
    config=$(sync_config) || return 1
    key=$(sed -n 's/.*<apikey>\([A-Za-z0-9_-]*\)<\/apikey>.*/\1/p' "$config" | head -n 1)
    # The first address after <gui> is its own
    address=$(sed -n '/<gui/,/<\/gui>/s/.*<address>\([^<]*\)<\/address>.*/\1/p' "$config" | head -n 1)
    grep -q '<gui[^>]* tls="true"' "$config" && scheme=https
    address=${address/#0.0.0.0/127.0.0.1}
    # Through its input, because other users can see the arguments of a program. The
    # certificate is one that Syncthing made itself.
    printf 'header = "X-API-Key: %s"\nurl = "%s://%s/rest/db/completion"\n' "$key" "$scheme" "$address" |
        curl --silent --insecure --max-time 5 --config - | tr ',{}' '\n' | awk -F ': *' '
            /"completion"/ { percent = $2 }
            /"needBytes"/ { bytes = $2 }
            END { if (percent == "") print "-"; else printf "%d %.0f\n", percent, bytes }'
}

# The folders that are synced, a line for each
sync_folders() {
    local config
    config=$(sync_config) || return
    sed -n 's/.*<folder .* path="\([^"]*\)".*/\1/p' "$config" | sed 's/&amp;/\&/g' | while IFS= read -r folder; do
        expand_path "$folder"
    done
}

list_conflicts() {
    sync_folders | while IFS= read -r folder; do
        find "$folder" -name .stversions -prune -o -name '*.sync-conflict-*' -print 2>/dev/null
    done
}

gadget_status() {
    local percent left conflicts
    sync_config >/dev/null || return
    conflicts=$(cached 600 list_conflicts | grep -c .)
    read -r percent left < <(cached 10 ask_syncthing)
    if [ "$conflicts" -eq 1 ]; then paint red "1 conflict"
    elif [ "$conflicts" -gt 1 ]; then paint red "$conflicts conflicts"
    elif [ "$percent" = - ]; then paint red "not running"
    elif [ "${left:-0}" -gt 0 ]; then paint yellow "$percent%, $(human "$left") left"
    fi
}
