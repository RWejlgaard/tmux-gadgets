LIST_ENTER="use it"
LIST_EMPTY="No cloud is set up."

items() {
    local cloud state id name colour before=""
    while IFS=$'\t' read -r cloud state id name; do
        [ "$cloud" = "$before" ] || printf '\t\t%s\n' "$cloud"
        before=$cloud
        colour=""
        [ "$state" = current ] && colour=2
        is_red "$name" && [ "$state" = current ] && colour=1
        [ "$id" = "$name" ] || name="$name ($id)"
        printf '%s %s\t%s\t%s\n' "$cloud" "$id" "$colour" "$name"
    done < <(list_accounts)
}

on_choose() {
    local cloud=${1%% *} name=${1#* }
    case "$cloud" in
        # A running shell can't be changed from outside
        AWS)
            tmux new-window -n "$(plain "$name")" -e "AWS_PROFILE=$name"
            exit 0
            ;;
        GCP) act "Switching..." gcloud config configurations activate "$name" ;;
        AZURE) act "Switching..." az account set --subscription "$name" ;;
    esac
}

header() {
    printf '  %sFor AWS this opens a new window, the others change everywhere.%s' "$DIM" "$RESET"
}

list_menu
