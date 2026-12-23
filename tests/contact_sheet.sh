#!/usr/bin/env bash
# Build a labelled index without changing any source capture.
set -euo pipefail
cd -- "$(dirname -- "$0")/../benchmarks/comparison"
styles=(Cove Blocky Smooth Hybrid)
files=()
for view in ground shore peak forest cliff tunnel overview; do
    for style in 1 2 3; do
        files+=(-label "${styles[$style]}    /    ${view^}" "$style-$view.png")
    done
done
montage -font DejaVu-Sans -pointsize 17 -fill '#f4e7c9' -background '#132d34' \
    "${files[@]}" -tile 3x -geometry 512x288+5+5 -quality 91 sheet.jpg
