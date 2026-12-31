#!/usr/bin/env bash
# Each subcommand delegates to an isolated XDG_DATA_HOME fixture.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/details
case ${1:-test} in
    traversal)
        DETAIL_ROUTE=1 GROUND_ROUTE=1 TAG="${TAG:--b1}" ./tests/art_benchmark.sh 1800 5
        ;;
    profile)
        TAG=-off ./tests/art.sh detail_cost 0 --disable-vsync
        TAG=-on ./tests/art.sh detail_cost 0
        ./tests/art.sh detail_stress 0 --disable-vsync
        ./tests/art.sh detail_native 0 --fullscreen --resolution "${SIZE:-2880x1800}" --disable-vsync
        ;;
    gallery)
        ./tests/art.sh details 0 --disable-vsync
        python3 -B tests/details_gallery.py
        ;;
    motion)
        mkdir -p docs/details
        ./tests/art.sh detail_motion 0 --disable-vsync
        for view in Sand Close; do
            dir=benchmarks/details
            ffmpeg -loglevel error -y -framerate 24 -i "$dir/$view-motion-0-%03d.jpg" \
                -framerate 24 -i "$dir/$view-motion-1-%03d.jpg" \
                -filter_complex "[0:v][1:v]hstack,drawtext=text='4B    /    Salish':x=30:y=26:fontsize=32:fontcolor=white:box=1:boxcolor=0x102f33@0.85:boxborderw=12,drawtext=text='4B.1    /    Medium':x=1630:y=26:fontsize=32:fontcolor=white:box=1:boxcolor=0x102f33@0.85:boxborderw=12" \
                -frames:v 144 -c:v libx264 -preset veryfast -threads 4 -crf 16 -pix_fmt yuv420p -movflags +faststart "$dir/$view.mp4"
            ffmpeg -nostdin -loglevel error -y -i "$dir/$view.mp4" -map 0:v -c:v libx264 \
                -preset medium -threads 8 -crf 24 -pix_fmt yuv420p -movflags +faststart "docs/details/$view.mp4"
        done
        ;;
    test)
        shift || true
        DETAIL_TEST=1 TAG="-b1${TAG:-}" ./tests/ground_test.sh "$@"
        ;;
    *) exit 2 ;;
esac
