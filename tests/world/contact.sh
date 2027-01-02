#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/../.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export ISLAND_TEST_HOME="$sandbox" XDG_DATA_HOME="$sandbox"
mkdir -p benchmarks/world
log=benchmarks/world/contact-$(date +%s).log
limit=180
if [[ ${TRAVEL:-0} == 1 ]]; then limit=900; fi
# Ten separate plans and twenty gated landings in the cliff survey.
if [[ ${ROCK_SITES:-0} == 1 ]]; then limit=1000; fi
timeout -k 5 "$limit" ./run.sh "$@" -- --island contact 2>&1 | tee "$log"
grep -q '^CONTACT failures=0' "$log"
! grep -E 'ERROR:|leaked' "$log" || exit 1
