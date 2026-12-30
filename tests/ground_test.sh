#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/ground
touch benchmarks/.gdignore
home=$(mktemp -d)
trap 'rm -rf -- "$home"' EXIT
export XDG_DATA_HOME="$home"
limit=100
if [[ ${DETAIL_TEST:-0} == 1 ]]; then limit=240; fi
for action in write read; do
    log="benchmarks/ground/test-$action${TAG:-}.log"
    timeout -k 5 "$limit" ./run.sh --resolution 1600x900 "$@" -- --island art "ground_$action" 0 2>&1 | tee "$log"
    grep -q '^END GROUND PASS' "$log"
    ! grep -Eq 'ERROR:|leaked|FAILED' "$log" || exit 1
done
