# Stage 4C.2 · Terrain streaming and collision reliability

**Recommendation — hold Stage 4D.** The Zenbook sustained about 60 FPS on the three synchronized long routes. It missed a strict 16.67 ms p95. The terrain and contact fixes are useful at walking speed. Forward coverage at 80 km/h, native publication latency and the UHD 620 comparison remain open. No production population, transport or other new gameplay system was added.

## What changed

* A failed vertical landing ray now has four shorter attempts along the original column. The player still needs loaded ground and clearance. Relocations expose progress, keep the walker gated on failure and offer recovery. The harness reports a stalled recovery screen instead of waiting indefinitely.
* Ground decoration reads small aligned voxel tiles, limits integration between candidates and runs after the viewer and boulders. Rock placement can resume partway through a cell. It skips unreachable corners, preallocates geometry, constructs hulls on demand and waits for local terrain publication on arrival. Editing, moving away and leaving the world invalidate work.
* Graph and presentation setup reuse immutable regional arrays. Water-grid indexing preserves the original wrap and rounding. The terrain vertex shader skips unused palette slots. Salish appearance, horizon, view distance, collision layers, freshwater, rock forms, island planning, 0.5 m edits and save formats retain their existing settings.
* New disposable probes cover triangle boundaries, motion, vehicle-sized sampling, excavations, field bytes, visual controls, request lifetimes and long exploration. The single native viewer and the pinned extension still own terrain streaming. See [streaming changes](STREAMING_OPTIMIZATION.md).

## Local measurements

ASUS Zenbook, Core Ultra 7 155U, Intel MTL, 30 GiB RAM, Fedora 45 KDE Wayland, Mesa 26.3.2, Godot 4.8 stable, pinned Voxel Tools. The first matched pair used XWayland, Compatibility, 1600 × 900 Medium at 100%, seed 158, AC balanced. The 90 s route requested VSync. Other rows are uncapped. Each cell gives the original value followed by the first revised measurement. See the [full tables, final retest, power conditions and commands](STAGE_04C2_BENCHMARKS.md).

| Trial | FPS | p95 ms | Worst ms | Peak detail / rock ms |
|---|---:|---:|---:|---:|
| Harbor, first visit | 238.31 → 236.83 | 5.25 → 5.03 | 10.98 → 8.22 | 5.94 / 2.47 → 1.50 / 2.38 |
| G, 50 km/h | 59.90 → 59.94 | 17.26 → 17.35 | 33.79 → 31.12 | 9.68 / 4.18 → 2.38 / 3.35 |
| G, 80 km/h | 186.25 → 209.56 | 8.78 → 6.40 | 15.85 → 13.30 | 11.31 / 3.21 → 2.07 / 3.62 |
| Five fixed views | 190.15 → 194.40 | 7.04 → 6.90 | 8.13 → 8.61 | — |

The clearest gain was lower ground detail integration cost. G50 cumulative integration fell 46%. Cumulative boulder work increased from 360 to 482 ms. G50 peak native jobs barely changed, from 4,550 to 4,546. Both had zero intervals over 50 ms. No reduction of such stalls can be demonstrated here. Time from production setup to movement release varied. On a separate cache trial it was 4.020 s with fresh private graphics caches and 2.604 s reusing them. The planning phase is separate. Cold acceleration remains unproven.

**After the final restore fix**, G80 again improved relative to baseline, giving 202.43 FPS and 6.414 ms p95. G50 gave 59.78 FPS and 17.301 ms p95. Detail and boulder peaks fell to 1.81 and 2.85 ms. Intervals above 25 ms rose to 19, against eight originally and four on the first revised run. The synchronized pacing goal remains open. The uncapped first harbor visit fell to 231.96 FPS.

## Physical support

A stationary ray on a shared edge missed 600 times in 600 repeated attempts across twenty points while the queue was empty. The two triangles at the first point belong to one resident body. Changing the ray's vertical extent recovered the surface. All 114 raw misses in a scan of 8,192 columns had successful same-column retries and capsule sweeps. Exact grid-aligned travel explains how [Stage 4C.1](STAGE_04C1_BENCHMARKS.md) could see 1,237 point misses with zero unmeshed centers. The original positions are unavailable for individual classification.

On signed continuous ground there was no unexplained sweep loss or observed fall-through. Short casts still failed correctly in an excavation beside a supported bank. The controller retained the existing movement and relocation checks. The four-wheel fixture found no unsupported loaded samples, but 5,016 of 48,000 stations at 80 km/h were outside the verified area for an assumed 48.93 m stop. The estimate depends on the chosen reaction time and deceleration. These tests cannot authorize driving. See [collision evidence](COLLISION_RELIABILITY.md).

## Sustained use and cleanup

| Completed run | Frames | FPS | p95 / p99 ms | Worst ms | Over 50 ms | Peak native tasks |
|---|---:|---:|---:|---:|---:|---:|
| G, 30 minutes, 25 km | 107,972 | 59.984 | 17.390 / 17.875 | 34.094 | 0 | 5,105 |
| Survey, two hours, 160 km | 431,851 | 59.979 | 17.489 / 18.183 | 50.185 | 1 | 7,736 |
| Controller, 30 minutes, 8.43 km on foot plus flight | 107,962 | 59.979 | 17.860 / 18.705 | 43.076 | 0 | 20,678 |

All 1,676 raw G misses recovered by both methods. The survey crossed water. Its 17,326 unresolved sweeps all mapped to nearest sea cells, with none on mapped land. Ocean depth and submerged collision remain unverified. The real controller recorded zero missing supports, below-ground events or unmeshed crossings. Power changed during the long tests. All three preceded the final rock startup guard. The guard has separate short-run and fault-injection coverage.

The survey visited 1,527 distinct 64 m bins. Process RSS rose from 261 MiB before planning to 527 MiB, then remained at 511 MiB after scene cleanup. Native used blocks and reported tasks drained to zero. Weak-reference checks passed. The measured increment fits the 1 GiB target in these workloads. Remaining process memory and late growth warrant tracking. The pinned API cannot attribute all retained memory, oldest native job age or individual mesh and physics attachment costs. [Lifetime results](RESOURCE_LIFETIME.md) separate reusable caches from unaccounted residence.

## Fidelity, compatibility and test history

**Fields.** A byte comparison covered 2,483 overlapping and aligned requests across v1–v5, ten seeds and six LODs. All 111,080,634 bytes of SDF, indices and weights matched. A trial that filled regional data outside land changed 4,762 bytes and was discarded. V5 still costs approximately 1.7 times v4 in the six-cliff probe. Native image sampling and noise are the first profiling priorities. See [generator controls](GENERATOR_PERFORMANCE.md).

**Images.** Inspect [before and after](streaming/paired.jpg) and [845305 support](streaming/contacts.jpg). The close image matched exactly. Small changes in two other views were concentrated on moving water. All 96 active boulders in the ten-cliff sample had vertices above and below terrain and all 480 contacts matched within 1 cm. Its owner disappeared on excavation and returned on undo. The 53-pose gallery, motion comparisons and [render controls](RENDERING_PERFORMANCE.md) retain full-quality defaults. Terrain fragment work showed the greatest consistent sensitivity. Aggregate GPU occupancy cannot price a single pass.

**Saves.** In two separate processes per restart suite, v1–v5 preserved world metadata, edited probes, exact stored position and both rotation vectors. After settling, the live controller was within 10 cm and both rotations matched to engine tolerance. Versions with water restored the suppression state. Twenty independent v4 visits each saved and restored. Disposable 845305 readers checked edited rock identities and millimeter positions. Personal islands were never used. This evidence covers generated compatibility fixtures, independently of any particular private save.

**Regression coverage.** Smoke and settings, optional Lab, production terrain, island verification, character recipes, ground object write/read, all 330 rock forms, world lab unit checks, island restart, movement, graphical comparisons, direction reversals, tunnel history, contact tests, relocation and cleanup ran on this host. The [benchmark log](STAGE_04C2_BENCHMARKS.md) distinguishes developer-camera and controller results.

**Failures and corrections.** An early wait helper retained a freed terrain during an island switch. The corrected helper checks the current visit. The preliminary wheel search used the wrong height range on slopes and the first survey transfer started outside local coverage. The revised measurements center casts on local height and wait for survey readiness. One uncapped restore lost seven rocks and was stopped after an assertion left it running. A forced early-render reproduction consumed 29 cells before the first native request. The corrected stream consumed zero prematurely. Five subsequent uncapped writer/reader pairs matched their own snapshots, including three injected recovery trials and one dense stress trial. A forced recovery reproduced an indefinite wait in the old harness. The unmodified run passed on this Zenbook, so the original Lenovo timeout remains unattributed.

## Decision and comparison on the second computer

Use the same checkout, engine and extension on the Lenovo. Connect AC, record the power profile and scaling, leave the benchmark visible, and run `python3 tests/world/compare.py` from the repository root. It runs A twice, synchronized G50 and uncapped G80 sequentially. Copy the printed JSON file and compare only like renderer, output size, power and sync combinations. Repeat with `--wayland` separately. The Zenbook's native Wayland window was larger than requested. There is no new UHD 620 measurement or validated lower preset.

**Capacity assessment.** The 900p result supports further controlled experiments. A 2880 × 1800 uncapped sweep averaged 76.55 FPS but missed the p95 goal. Neither result establishes safe counts of trees, interiors or moving actors. Forest coverage and shadows compete with expensive terrain fragments. Buildings require visibility and interior partitioning. Residents, animals and robots need bounded local animation, navigation and simulation with remote events. Vehicles additionally require verified swept support ahead. Keep identities and persistent changes independent of render nodes and partition work by region. Retain the [provisional budgets](PERFORMANCE_BUDGETS.md), [architecture](WORLD_ARCHITECTURE.md) and [roadmap](LONG_TERM_ROADMAP.md) until representative content and hardware tests support revisions.
