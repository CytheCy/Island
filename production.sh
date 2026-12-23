#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p benchmarks
touch benchmarks/.gdignore
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export XDG_DATA_HOME="$sandbox" ISLAND_TEST_HOME="$sandbox"
run_case() {
    local log="benchmarks/production-$1.log"
    shift
    timeout -k 5 "$limit" ./run.sh "$@" 2>&1 | tee "$log"
    if grep -Eq 'ERROR:|leaked' "$log"; then exit 1; fi
    grep -Eq '^(RESULT|VERIFY PASS)' "$log"
}
if (( $# == 0 )); then set -- test; fi
case ${1:-test} in
    test|graphics)
        flags=(--headless)
        if [[ $1 == graphics ]]; then flags=(); fi
        limit=180
        for phase in write read; do run_case "$1-$phase" "${flags[@]}" -- --verify "$phase"; done
        ;;
    *)
        mode=$1
        distance=${2:-256}
        edge=${3:-32}
        duration=${4:-15}
        limit=$((duration+70))
        flags=(--resolution 1600x900)
        extra=()
        case $mode in
            pacing) ;;
            wayland) flags=(--display-driver wayland --resolution 840x470);;
            fullscreen) flags=(--fullscreen); extra=(--half);;
            throughput) flags+=(--disable-vsync);;
            tight) flags+=(--disable-vsync); extra=(--tight);;
            *) exit 2;;
        esac
        run_case "$mode-$distance-$edge-$duration" "${flags[@]}" -- --production "$distance" "$edge" "$duration" "${extra[@]}"
esac
