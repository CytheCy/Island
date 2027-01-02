#!/usr/bin/env bash
# Reproduce the old wait after a forced landing expiry in a disposable checkout.
# The original 160 s process limit is part of this diagnostic.
set -euo pipefail
cd -- "$(dirname -- "$0")/../.."
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
export GODOT="${GODOT:-$PWD/.tools/godot}"
git archive b43d3ce -- art coast game island lab production tests project.godot run.sh | tar -x -C "$stage"
cp -a --reflink=auto .godot addons "$stage/"
mkdir -p benchmarks/world
log="$PWD/benchmarks/world/legacy-timeout-$(date +%s).log"
echo "$log"
# Force only the elapsed-clock predicate. Keep the old queue and wait loops.
python3 - "$stage/tests/rock_test.gd" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
source = path.read_text()
line = '\t\tterrain.relocate(anchor)\n'
assert source.count(line) == 1
path.write_text(source.replace(line, line + """\t\tterrain.started -= 15001
\t\tfor i in 30:
\t\t\tawait get_tree().process_frame
\t\tprint("FORCED expiry recovery=",terrain.recovery_needed," loading=",game.loading," queue=",terrain.counts())
"""))
PY
status=0
"$stage/tests/rocks.sh" --disable-vsync >"$log" 2>&1 || status=$?
grep '^FORCED expiry recovery=true loading=true' "$log"
if [[ $status != 124 ]] || grep -Eq 'ERROR:|^NEAR |END ROCK PASS' "$log"; then
    tail -15 "$log"
    exit 1
fi
echo 'Reproduced the old 160 s timeout after forced expiry'
