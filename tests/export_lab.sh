#!/usr/bin/env bash
# Supply the official 4.8 release template at .tools/templates/linux_release.x86_64.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
out=$(mktemp -d "$PWD/.tools/check-export-XXXXXX")
trap 'rm -rf -- "$out"' EXIT
mkdir "$out/source" "$out/bin"
cp -r game coast lab production tests addons project.godot "$out/source"
cat > "$out/source/export_presets.cfg" <<PRESET
[preset.0]
name="Lab"
platform="Linux"
runnable=true
export_filter="all_resources"
include_filter=""
exclude_filter=""
[preset.0.options]
custom_template/release="$PWD/.tools/templates/linux_release.x86_64"
binary_format/architecture="x86_64"
PRESET
mkdir -p "$out/source/.godot"
echo "res://addons/zylann.voxel/voxel.gdextension" > "$out/source/.godot/extension_list.cfg"
engine=${GODOT:-.tools/godot}
"$engine" --path "$out/source" --headless --import
"$engine" --path "$out/source" --headless --export-release Lab "$out/bin/island.x86_64"
export XDG_DATA_HOME="$out/data"
ls -l "$out/bin"
timeout -k 5 100 "$out/bin/island.x86_64" --headless -- --lab-test "$@"
