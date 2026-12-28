NAME="Containers"
LABEL="CTR:"
CATEGORY="Development"
ABOUT="How many containers are running. Red if one is unhealthy or keeps restarting."
MENU="Start, stop, logs, and a shell in a container"
MENU_SIZE=84x24
NEEDS="podman, docker or nerdctl"
SETTINGS=(
    "engine|Engine|auto,podman,docker,nerdctl|auto"
)

engine() {
    local name
    name=$(setting engine)
    if [ "$name" != auto ]; then
        command -v "$name"
        return
    fi
    for name in podman docker nerdctl; do
        command -v "$name" && return
    done
    return 1
}

# list_containers <engine>: prints "<id> <tab> <name> <tab> <status> <tab> <image>",
# where the status is like "Up 2 hours (healthy)" or "Exited (0) 3 days ago"
list_containers() {
    "$1" ps --all --format "{{.ID}}"$'\t'"{{.Names}}"$'\t'"{{.Status}}"$'\t'"{{.Image}}" </dev/null
}

gadget_status() {
    local engine running bad
    engine=$(engine) || return
    read -r running bad < <(cached 10 list_containers "$engine" | awk -F'\t' '
        $3 ~ /^Up/ { running++ }
        $3 ~ /unhealthy|^Restarting/ { bad++ }
        END { print running + 0, bad + 0 }')
    if [ "$bad" -gt 0 ]; then
        paint red "$running, $bad failing"
    elif [ "$running" -gt 0 ]; then
        paint green "$running"
    fi
}
