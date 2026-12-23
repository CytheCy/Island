#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p benchmarks
touch benchmarks/.gdignore
flags=(--headless)
if [[ ${1:-} == --graphics ]]; then flags=(); shift; fi
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox"
log=benchmarks/lab-test.log
timeout -k 5 150 ./run.sh "${flags[@]}" "$@" -- --lab-test 2>&1 | tee "$log"
grep -q '^LAB PASS' "$log"
if grep -E 'ERROR:|leaked' "$log"; then exit 1; fi
