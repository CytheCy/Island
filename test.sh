#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p benchmarks
touch benchmarks/.gdignore
args=(--headless)
if [[ ${1:-} == --graphics ]]; then args=(); shift; fi
timeout -k 5 45 ./run.sh "${args[@]}" "$@" -- --smoke 2>&1 | tee benchmarks/test.log
grep -q '^SMOKE PASS' benchmarks/test.log
! grep -E 'ERROR:|SCRIPT ERROR' benchmarks/test.log || exit 1
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox" ISLAND_TEST_HOME="$sandbox"
for mode in --write --read; do
    timeout -k 5 20 ./run.sh --headless -- --settings-test "$mode" 2>&1 | tee -a benchmarks/test.log
done
grep -q '^SETTINGS PASS' benchmarks/test.log
if grep -q 'ERROR:' benchmarks/test.log; then exit 1; fi
