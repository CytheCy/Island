#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
engine=${GODOT:-}
if [[ -z "$engine" ]]; then
    if [[ -x .tools/godot ]]; then engine=.tools/godot
    else engine=$(command -v godot4 || command -v godot || true)
    fi
fi
[[ -n "$engine" ]] || { echo 'Set GODOT to the Godot 4.8 executable (see README.md).' >&2; exit 1; }
exec "$engine" --path "$PWD" "$@"
