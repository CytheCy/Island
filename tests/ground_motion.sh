#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
dir=benchmarks/ground
ffmpeg -loglevel error -y -framerate 24 -i "$dir/motion-0-%03d.jpg" -framerate 24 -i "$dir/motion-1-%03d.jpg" \
    -filter_complex "[0:v][1:v]hstack,drawtext=text='4A.1     /     Salish':x=24:y=24:fontsize=34:fontcolor=white:box=1:boxcolor=0x102f33@0.9:boxborderw=12,drawtext=text='4B     /     Salish':x=1624:y=24:fontsize=34:fontcolor=white:box=1:boxcolor=0x102f33@0.9:boxborderw=12" \
    -frames:v 144 -c:v libx264 -preset veryfast -threads 4 -crf 16 -pix_fmt yuv420p -movflags +faststart "$dir/walk.mp4"
