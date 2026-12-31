#!/usr/bin/env bash
# Always run one graphical process at a time. Stop after a failed or interrupted run.
set -euo pipefail
cd -- "$(dirname -- "$0")/../.."
visit() {
    python3 tests/world/lab.py "$@" --seconds "${DURATION:-15}"
}
case ${1:-cases} in
    cases)
        for scene in A B C D E F; do visit "$scene" --off --capture; done
        visit B cutout=0 --off
        visit B shadows=0 --off
        visit E moving=0 animation=0 --off
        visit E skin=0 --off
        for level in 50 100 200; do
            visit H people="$level" herd="$((level*2/5))" machines="$((level*2/5))" \
                traffic="$((level/2))" foliage="$((level*3))" --off
        done
        ;;
    controls)
        visit A platform=1 --off --capture
        visit F lights=0 --off
        visit E moving=0 --off
        visit E people=0 machines=0 traffic=0 vessels=0 --off
        ;;
    speeds)
        for speed in 5 15 30 50 80; do visit G speed="$speed" --off; done
        ;;
    display)
        for scene in A E; do
            visit "$scene"
            visit "$scene" --off --fullscreen --size "${SIZE:-1920x1080}"
            for renderer in mobile forward_plus; do visit "$scene" --renderer "$renderer" --off; done
        done
        ;;
    endurance) python3 tests/world/lab.py G --seconds 1800 checkpoint=60 ;;
    *) exit 2 ;;
esac
