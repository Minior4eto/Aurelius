#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CONFIG_HOME="${AURELIUS_PREVIEW_ROOT:-$HOME/.cache/aurelius-preview}"
export AURELIUS_WRITER="$PWD/tools/settings.py"
# Generation 6 has Python in the Nix closure of the installed settings command.
if command -v python3 >/dev/null; then
    AURELIUS_PYTHON=$(command -v python3)
else
    AURELIUS_PYTHON=$(awk '$1=="exec" && $2 ~ /^\/nix\/store\/.*\/bin\/python3$/ {print $2}' "$(command -v aurelius-settings)")
fi
export AURELIUS_PYTHON
case "${1:-start}" in
    start) "$AURELIUS_PYTHON" -I "$AURELIUS_WRITER" state >/dev/null || true
           exec quickshell -n -p "$PWD/desktop/preview.qml" ;;
    stop) exec quickshell kill -p "$PWD/desktop/preview.qml" ;;
    *) exec "$AURELIUS_PYTHON" -I "$AURELIUS_WRITER" "$@" ;;
esac
