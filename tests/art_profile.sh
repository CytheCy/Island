#!/usr/bin/env bash
# Same camera samples in all five styles. Use a disposable Mesa and Godot shader cache
# for the cold run, leaving the user's ordinary cache intact.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
cache=$(mktemp -d)
trap 'rm -rf -- "$cache"' EXIT
log=benchmarks/art/profile-power.csv
mkdir -p benchmarks/art
echo 'time,AC,profile' > "$log"
sample_profile() {
    echo "$(date -Iseconds),$(cat /sys/class/power_supply/AC0/online || echo NA),$(cat /sys/firmware/acpi/platform_profile || echo NA)" >> "$log"
}
sample_profile
TAG=-off ./tests/art.sh pacing 0 --disable-vsync --quit-after 28000
sample_profile
TAG=-on ./tests/art.sh pacing 0 --quit-after 14000
sample_profile
./tests/art.sh features 0 --disable-vsync --quit-after 6000
sample_profile
TAG=-cold XDG_CACHE_HOME="$cache" MESA_SHADER_CACHE_DIR="$cache" ./tests/art.sh switch 0 --quit-after 2400
sample_profile
