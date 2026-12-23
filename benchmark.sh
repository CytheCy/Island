#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p benchmarks
touch benchmarks/.gdignore
if (( $# == 0 )); then set -- forward_plus mobile gl_compatibility; fi
failed=0
for method in "$@"; do
    case "$method" in forward_plus|mobile|gl_compatibility) ;; *) exit 2 ;; esac
    log="benchmarks/$method.log"
    if ! timeout 90 ./run.sh --rendering-method "$method" --resolution "${SIZE:-1600x900}" \
        --disable-vsync -- --benchmark "$method" 2>&1 | tee "$log" ||
        ! grep -q '^RESULT ' "$log" || grep -q 'ERROR:' "$log"; then
        echo "Benchmark failed for $method" >&2
        failed=1
    fi
done
exit "$failed"
