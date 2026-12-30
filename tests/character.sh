#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/character
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox"
for pass in write read unit examples; do
    log="benchmarks/character/test-$pass.log"
    timeout 160 ./run.sh --headless -s tests/character.gd -- "$pass" 2>&1 | tee "$log"
    grep -q 'PASS' "$log"
    ! grep -Eq 'ERROR|leaked' "$log" || exit 1
done
