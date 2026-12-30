#!/usr/bin/env bash
# Run one window at a time. Every invocation uses disposable user data.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/ground
case ${1:-profile} in
    traversal)
        GROUND_ROUTE=1 TAG=-b ./tests/art_benchmark.sh 1800 5
        ;;
    gallery)
        ./tests/art.sh ground 0
        ./tests/art.sh ground_native 0 --fullscreen --resolution 2880x1800
        python3 tests/ground_gallery.py
        ;;
    motion)
        ./tests/art.sh ground_motion 0
        ./tests/ground_motion.sh
        ;;
    profile)
        cache=$(mktemp -d)
        trap 'rm -rf -- "$cache"' EXIT
        mkdir -p "$cache"/{direct,switch}
        TAG=-off ./tests/art.sh ground_cost 0 --disable-vsync
        TAG=-on ./tests/art.sh ground_cost 0
        ./tests/art.sh ground_features 0 --disable-vsync
        ./tests/art.sh ground_switch 0
        XDG_CACHE_HOME="$cache/direct" MESA_SHADER_CACHE_DIR="$cache/direct" TAG=-b-cold ./tests/art.sh 15 5
        XDG_CACHE_HOME="$cache/switch" MESA_SHADER_CACHE_DIR="$cache/switch" TAG=-cold ./tests/art.sh ground_switch 0
        ;;
    *) exit 2 ;;
esac
