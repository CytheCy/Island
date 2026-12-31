#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/rocks
export ROCK_SURVEY=1
batch() {
    local log="benchmarks/rocks/survey-$1.log"
    ./run.sh --headless -s tests/character_survey.gd -- "$@" > "$log" 2>&1
    [[ $(grep -c '^MATCH ' "$log") == "$2" ]] && ! grep -Eq 'ERROR|FAILED' "$log"
}
jobs=()
for key in 845301 845371 845441 845511 845581; do
    batch "$key" 70 default &
    jobs+=("$!")
done
batch 723501 100 held &
jobs+=("$!")
batch 650100 54 extreme
batch 970800 8 new
for pid in "${jobs[@]}"; do wait "$pid"; done
python3 -B tests/rock_survey.py
