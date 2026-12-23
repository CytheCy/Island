#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p benchmarks/comparison
touch benchmarks/.gdignore
mode=${1:-throughput}
distance=${2:-128}
duration=${3:-30}
flags=(--resolution 1600x900)
extra=()
if [[ ${OCTREE:-0} == 1 ]]; then extra+=(--octree); fi
case "$mode" in
  gallery) extra+=(--gallery); flags+=(--disable-vsync);;
  sustain) duration=300;;
  pacing) ;;
  throughput) flags+=(--disable-vsync);;
  forward) flags+=(--disable-vsync --rendering-method forward_plus);;
  fullscreen) flags=(--fullscreen); extra+=(--half);;
  *) exit 2;;
esac
if [[ ${BARE:-0} == 1 ]]; then extra+=(--bare); fi
for style in ${STYLES:-1 2 3}; do
    [[ "$style" =~ ^[123]$ ]] || exit 2
    [[ "$distance" =~ ^(64|128|256|512|1024)$ ]] || exit 2
    if [[ "$style" == 1 && "$distance" -gt 256 ]]; then echo "Use STYLES=3 for distant LOD tests"; exit 2; fi
    log="benchmarks/lab-$mode-$distance-$style.log"
    timeout -k 5 "$((duration+100))" ./run.sh "${flags[@]}" -- --lab "$style" "$distance" "$duration" "${extra[@]}" 2>&1 | tee "$log"
    if grep -Eq 'ERROR:|leaked' "$log"; then exit 1; fi
    if [[ $mode != gallery ]]; then grep '^RESULT ' "$log"; fi
done
if [[ $mode == gallery ]] && command -v montage >/dev/null; then
    tests/contact_sheet.sh
fi
