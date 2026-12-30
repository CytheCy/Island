#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/ground benchmarks/art benchmarks/salish
touch benchmarks/.gdignore
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox"
mode=$1 style=$2
shift 2
log="benchmarks/art/${mode}-${style}${TAG:-}.log"
timeout -k 5 2400 ./run.sh --resolution 1600x900 "$@" -- --island art "$mode" "$style" 2>&1 | tee "$log"
grep -q '^END ' "$log"
! grep -Eq 'ERROR:|leaked|FAILED' "$log" || exit 1
