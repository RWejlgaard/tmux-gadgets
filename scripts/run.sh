#!/usr/bin/env bash

# Runs a script of a gadget, with the library and its gadget.sh loaded:
#   run.sh <gadget> <script> [argument...]
# open.sh gets a client and a column first, which end up in CLIENT and MENU_X.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$ROOT/lib/common.sh"
. "$ROOT/lib/ui.sh"
. "$ROOT/lib/graph.sh"
. "$ROOT/lib/list.sh"

load_gadget "$1" || exit 1
script="$GADGET_DIR/$2.sh"
if [ "$2" = open ]; then
    CLIENT=$3 MENU_X=${4#-}
    shift 2
fi
shift 2
# shellcheck source=/dev/null
. "$script" "$@"
