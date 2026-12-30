#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p benchmarks/character
log=benchmarks/character/power.csv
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
./islands.sh 1800 | tee benchmarks/character/sustained.log
