#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/rocks docs/rocks
./tests/art.sh rock_walk 0 --disable-vsync
for view in walk turn; do
    ffmpeg -nostdin -y -loglevel error -framerate 24 -i "benchmarks/rocks/$view-4-%03d.jpg" \
        -framerate 24 -i "benchmarks/rocks/$view-5-%03d.jpg" \
        -filter_complex "[0:v][1:v]hstack,drawtext=text='4B.1    /    v4':x=28:y=24:fontsize=34:fontcolor=white:box=1:boxcolor=0x102d31@0.9:boxborderw=10,drawtext=text='4C    /    v5':x=1628:y=24:fontsize=34:fontcolor=white:box=1:boxcolor=0x102d31@0.9:boxborderw=10" \
        -frames:v 96 -c:v libx264 -preset veryfast -threads 6 -crf 20 -pix_fmt yuv420p -movflags +faststart "docs/rocks/$view.mp4"
done
