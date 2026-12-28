. "$ROOT/lib/system.sh"

NAME="Kubernetes"
LABEL="K8S:"
CATEGORY="Development"
ABOUT="The cluster and namespace that kubectl uses. Red when that is production."
MENU="Switch to another one"
MENU_SIZE=70x18
NEEDS="kubectl"
SETTINGS=(
    "red|Red if the name has|text|prod"
)

# Prints "<current or -> <tab> <context> <tab> <namespace>" for each context
list_contexts() {
    local current
    current=$(kubectl config current-context)
    # A context without a namespace uses the default one
    kubectl config view -o jsonpath='{range .contexts[*]}{.name}{"\t"}{.context.namespace}{"\n"}{end}' |
        awk -F'\t' -v current="$current" '$1 != "" { print ($1 == current ? "current" : "-") "\t" $1 "\t" ($2 == "" ? "default" : $2) }'
}

# is_red <context>
is_red() {
    [ -n "$(setting red)" ] && [[ "$1" = *"$(setting red)"* ]]
}

gadget_status() {
    local context namespace text
    has kubectl || return
    IFS=$'\t' read -r _ context namespace < <(cached 5 list_contexts | grep '^current')
    [ -z "$context" ] && return
    # The names of cloud providers are long: only the last part of them
    text=$(plain "${context##*[/:]}")
    [ "$namespace" = default ] || text+="/$(plain "$namespace")"
    is_red "$context" && paint red "$text" || paint green "$text"
}
