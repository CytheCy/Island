#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/art benchmarks/salish
log=benchmarks/art/power-$1${TAG:-}.csv
if [[ $1 == profile ]]; then log=benchmarks/salish/profile-power.csv; fi
echo 'time,online,status,profile,energy_uWh,power_uW' > "$log"
sample_power() {
    local file
    date -Iseconds | tr -d '\n'
    for file in /sys/class/power_supply/AC0/online /sys/class/power_supply/BAT0/status /sys/firmware/acpi/platform_profile /sys/class/power_supply/BAT0/{energy_now,power_now}; do
        if [[ -r "$file" ]]; then printf ',%s' "$(<"$file")"; else printf ',NA'; fi
    done
    echo
}
while true; do sample_power >> "$log"; sleep 15; done &
logger=$!
trap 'kill "$logger" 2>/dev/null || true; sample_power >> "$log"' EXIT
duration=$1
shift
if [[ $duration == profile ]]; then
    cache=$(mktemp -d)
    trap 'kill "$logger" 2>/dev/null || true; sample_power >> "$log"; rm -rf -- "$cache"' EXIT
    TAG=-a1-off ./tests/art.sh pacing 0 --disable-vsync --quit-after 32000
    TAG=-a1-on ./tests/art.sh pacing 0 --quit-after 15000
    TAG=-a1 ./tests/art.sh ridgecost 0 --disable-vsync --quit-after 16000
    TAG=-a1 ./tests/art.sh switch 0 --quit-after 2400
    TAG=-a1-cold XDG_CACHE_HOME="$cache" MESA_SHADER_CACHE_DIR="$cache" ./tests/art.sh switch 0 --quit-after 2400
    exit 0
fi
for style in "$@"; do
    ./tests/art.sh "$duration" "$style"
done
