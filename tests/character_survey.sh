#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/character
touch benchmarks/.gdignore
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
batch() {
    local first=$1 count=$2 group=$3 log="benchmarks/character/$1.log"
    XDG_DATA_HOME="$sandbox/$first" ./run.sh --headless -s tests/character_survey.gd -- "$first" "$count" "$group" > "$log" 2>&1
    [[ $(grep -c '^SURVEY ' "$log") == "$count" ]] && ! grep -Eq 'ERROR|FAILED' "$log"
}
if [[ ${1:-} == timing ]]; then
    export XDG_DATA_HOME="$sandbox"
    log=benchmarks/character/sequential.log
    ./run.sh --headless -s tests/character_survey.gd -- 845301 100 timing > "$log" 2>&1
    for key in 845530 845571 845643; do
        ./run.sh --headless -s tests/character_survey.gd -- "$key" 1 timing >> "$log" 2>&1
    done
    [[ $(grep -c '^TIME ' "$log") == 103 ]]
    ! grep -Eq 'ERROR|FAILED' "$log" || exit 1
elif [[ ${1:-} == held ]]; then
    batch 723501 50 held &
    pid=$!
    batch 723551 50 held
    wait "$pid"
else
    jobs=()
    for key in 845301 845371 845441 845511 845581; do
        batch "$key" 70 default &
        jobs+=("$!")
    done
    batch 650100 54 extreme
    for pid in "${jobs[@]}"; do wait "$pid"; done
fi
