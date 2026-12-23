#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
mkdir -p .tools
file=.tools/vox.zip
if [[ ! -f $file ]]; then
    curl -fLSs https://github.com/Zylann/godot_voxel/releases/download/v1.7x/GodotVoxelExtension.zip -o "$file.tmp"
    mv "$file.tmp" "$file"
fi
echo "600737572a5e25541ba6f503e842a3717ba19afafa5474510a6ceff995a1d2d8  $file" | sha256sum -c -
unzip -oq "$file" '*/LICENSE.md' '*/voxel.gdextension*' '*/editor/*' '*/bin/*linux.*x86_64.so'
# Register before editor startup to avoid late native class registration on first scan.
mkdir -p .godot
entry=res://addons/zylann.voxel/voxel.gdextension
grep -Fqx "$entry" .godot/extension_list.cfg 2>/dev/null || echo "$entry" >> .godot/extension_list.cfg
./run.sh --headless --import
