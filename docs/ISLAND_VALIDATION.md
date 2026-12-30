# Accepting an island

1. Use the coarse field to estimate area and rescale. Reject scratch clipping and spans over 3,750 m before adding small detail. Cap generation at 64 attempts. After the first six candidates, smoothly ease the first four shape tendencies and outcrop frequency toward 0.28, reaching that fallback at attempt index 24. Rock and beach preferences stay fixed. Invalid counts, types and nonfinite or out-of-range settings fail before generation. Report exhausted attempts explicitly.
2. Sample the displaced footprint at 8 m and remove one-cell spurs and cuts by neighbor vote. Four-connected flood-fill removes fragments below 12 cells (768 m²), labels the largest component and tracks other land separately. Require at most 12 retained components, at least 97% in the largest and 4,500,000–5,500,000 m² in total. Count each dry sample once at 64 m². Flood ocean from outside. Fill up to 32 enclosed water cells and repeat validation once. Reject larger holes.
3. Require at least 96 m estimated ocean margin after shaping. Report width along X and length along Z including offshore rocks, in meters. Angle is the input spine rotation in radians from +X toward +Z. Count 8 m exposed grid edges for perimeter. This axis-aligned measurement tends to overstate diagonal lengths. Compare at fixed resolution.
4. Use axial and diagonal chamfer sweeps seeded at 4 m on either side of coast edges. Erode the principal land to samples more than 12 m inland. Require one connected core containing at least 99.5% of that remainder. This rejects most fragile isthmuses while allowing small spits. It cannot prove foot access on every slope. An open inlet with a robust connection around its head can remain.
5. Apply provisional relief without changing the sign. Require at least one accessible [harbor and landing](COASTLINE_GENERATION.md). The final spawn must also pass live collision checks.
6. Independently resample the continuous bilinear height field at 4 m and 2 m on the survey set. These samples test the unedited field. They do not estimate sediment processes, the area of a simplified mesh or geography after excavation.

## Reproduce

From the repository root with the verified extension installed and Godot 4.8 available, run the following. The offline survey uses the installed Python 3, Pillow, NumPy and DejaVu Sans. These are analysis tools only.

```bash
mkdir -p benchmarks
touch benchmarks/.gdignore
./run.sh --headless -s tests/island_plans.gd
./run.sh --headless -s tests/island_plans.gd -- 845301 100 > benchmarks/plans.log
python3 tests/island_diversity.py
./islands.sh verify --headless
./islands.sh verify
./islands.sh verify --display-driver wayland --resolution 840x470
./islands.sh travel
./islands.sh gallery
python3 tests/island_gallery.py
./islands.sh overview
./islands.sh meadow
```

Check the first run for PLAN TEST PASS and the survey for 100 PLAN rows without script errors. The plan unit test exercises invalid inputs, all-minimum, all-maximum and alternating settings at the minimum signed 32-bit seed, reproduction from effective inputs, configuration serialization, negative coordinates, overlapping graph buffers, differing request order and shared signs at four coarser levels. The survey checks sign, vertical bounds, component shares and site properties.

The island launcher creates disposable data homes. The integration check drives real previews, cancellation, history, terrain, a dig and material paint, same-seed separate saves, alternating restores, pose checks and cleanup. Travel checks active transition masks and actual controller displacement. Use the separate [production suite](STAGE_02B_REPORT.md) for damaged and interrupted checkpoint tests, undo, eviction and cross-process coverage. Graphical tests must run sequentially. A debug assertion can stop a coroutine. The launcher checks the log and uses a timeout.
