#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/rocks
touch benchmarks/.gdignore
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox"
for action in write read; do
    log="benchmarks/rocks/$action${TAG:-}.log"
    timeout 160 ./run.sh --resolution 1600x900 "$@" -- --island art "rock_$action" 0 2>&1 | tee "$log"
    grep -q '^END ROCK PASS' "$log"
    ! grep -Eq 'ERROR:|leaked|FAILED' "$log" || exit 1
done
