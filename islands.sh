#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p benchmarks benchmarks/hydro
touch benchmarks/.gdignore
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox"
mode=${1:-verify}
shift || true
if [[ $mode == restart ]]; then
    for pass in write read; do
        timeout -k 5 120 ./run.sh --headless -- --island "$pass" 2>&1 | tee "benchmarks/islands-$pass.log"
        grep -q "^END " "benchmarks/islands-$pass.log"
        ! grep -Eq "ERROR:|leaked" "benchmarks/islands-$pass.log" || exit 1
    done
    exit 0
fi
limit=240
if [[ $mode == rocks || $mode == climb || $mode == inspect || $mode == overviews || $mode == repeat || $mode == ascent ]]; then limit=600; fi
if [[ $mode =~ ^[0-9]+$ ]]; then limit=$((mode+120)); fi
timeout -k 5 "$limit" ./run.sh --resolution 1600x900 "$@" -- --island "$mode" 2>&1 | tee "benchmarks/islands-$mode.log"
grep -q '^END ' "benchmarks/islands-$mode.log"
! grep -Eq 'ERROR:|leaked' "benchmarks/islands-$mode.log" || exit 1
