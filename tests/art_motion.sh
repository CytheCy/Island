#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
styles=("Original Stage 3D" "Natural Pacific Northwest" "Cozy Storybook" "Detailed Voxel" "Painterly Hybrid")
dir=benchmarks/art
for i in 0 1 2 3 4; do
    ffmpeg -loglevel error -y -framerate 24 -i "$dir/motion-$i-%03d.jpg" -frames:v 72 \
        -vf "drawtext=text='158    /    ${styles[$i]}':fontcolor=white:fontsize=26:x=32:y=32:box=1:boxcolor=0x102d31@0.85:boxborderw=12" \
        -c:v libx264 -threads 3 -preset veryfast -crf 16 -pix_fmt yuv420p "$dir/walk-$i.mp4"
done
printf "file 'walk-%s.mp4'\n" 0 1 2 3 4 > "$dir/clips.txt"
ffmpeg -loglevel error -y -f concat -i "$dir/clips.txt" -c copy -movflags +faststart "$dir/comparison.mp4"
