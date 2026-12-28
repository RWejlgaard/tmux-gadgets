. "$ROOT/lib/system.sh"

NAME="Cloud account"
CATEGORY="Development"
ABOUT="The account that your cloud commands use: AWS, Google Cloud and Azure. Red when that is production."
MENU="Switch to another one"
MENU_SIZE=70x18
NEEDS="A cloud that is set up. For an AWS_PROFILE that you change in a shell, see the README"
SETTINGS=(
    "red|Red if the name has|text|prod"
)

# The profile of AWS is a variable in the shell of the pane. Linux shows the ones it
# started with, and a hook in the shell can tell about later changes.
aws_profile() {
    local pane option pid
    pane=$(current_pane '#{pane_pid} #{@gadgets-aws}')
    pid=${pane%% *} option=${pane#* }
    [ "$option" = "$pane" ] && option=""
    [ -z "$option" ] && [ -r "/proc/$pid/environ" ] &&
        option=$(tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null | sed -n 's/^AWS_PROFILE=//p' | head -n 1)
    [ -z "$option" ] && option=$(tmux show-environment AWS_PROFILE 2>/dev/null | sed -n 's/^AWS_PROFILE=//p')
    echo "${option:-default}"
}

AWS_FILES=("${AWS_CONFIG_FILE:-$HOME/.aws/config}" "${AWS_SHARED_CREDENTIALS_FILE:-$HOME/.aws/credentials}")
GCLOUD_DIR="${CLOUDSDK_CONFIG:-$HOME/.config/gcloud}"

# Prints "<cloud> <tab> <current or -> <tab> <id> <tab> <text>" for each account
list_accounts() {
    local current file name project
    if [ -f "${AWS_FILES[0]}" ] || [ -f "${AWS_FILES[1]}" ]; then
        current=$(aws_profile)
        cat "${AWS_FILES[@]}" 2>/dev/null | sed -nE 's/^\[(profile +)?([^] ]+)\].*/\2/p' | sort -u | grep -v '^sso-session' |
            awk -v current="$current" '
                { print "AWS\t" ($0 == current ? "current" : "-") "\t" $0 "\t" $0; if ($0 == current) seen = 1 }
                END { if (!seen && current != "default") print "AWS\tcurrent\t" current "\t" current }'
    fi
    if [ -d "$GCLOUD_DIR/configurations" ]; then
        current=$(cat "$GCLOUD_DIR/active_config" 2>/dev/null)
        for file in "$GCLOUD_DIR"/configurations/config_*; do
            [ -f "$file" ] || continue
            name=${file##*/config_}
            project=$(awk -F ' *= *' '$1 == "project" { print $2; exit }' "$file")
            printf 'GCP\t%s\t%s\t%s\n' "$([ "$name" = "${current:-default}" ] && echo current || echo -)" "$name" "${project:-$name}"
        done
    fi
    # One long line, with "name" and "isDefault" for each subscription
    if [ -f "$HOME/.azure/azureProfile.json" ]; then
        sed 's/"id"/\n"id"/g' "$HOME/.azure/azureProfile.json" | awk '
            match($0, /"name": *"[^"]*"/) {
                name = substr($0, RSTART, RLENGTH); sub(/^"name": *"/, "", name); sub(/"$/, "", name)
                print "AZURE\t" (/"isDefault": *true/ ? "current" : "-") "\t" name "\t" name
            }'
    fi
}

is_red() {
    [ -n "$(setting red)" ] && [[ "$1" = *"$(setting red)"* ]]
}

gadget_status() {
    local cloud name out=""
    while IFS=$'\t' read -r cloud _ _ name; do
        out+="${out:+  }$cloud: $(paint "$(is_red "$name" && echo red || echo green)" "$(plain "$name")")"
    done < <(list_accounts | awk -F'\t' '$2 == "current"')
    [ -n "$out" ] && printf '%s\n' "$out"
}
