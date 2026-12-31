# Stage 4C.1 measurements

## Host and method

December 31, 2026, base checkout `7a7e209`. Lenovo 81CT, Intel Core i5-8250U (4 cores, 8 threads), 7.5 GiB RAM shared with UHD 620 KBL GT2, Fedora 45 KDE Wayland, kernel 7.3.11-300.fc45.x86_64, i915, Mesa 26.3.3, OpenGL 4.6, GLES 3.2 and Vulkan 1.4.363. DP-1 at 1920 × 1080, 60 Hz and scale 1. AC connected, tuned balanced, balance_performance EPP, unlocked temperatures and clocks. Godot standard Linux x86-64 4.8.stable.official.6b1d9928d with pinned Voxel Tools 1.7x, four native general threads. The clean checkout lacked local binaries. Godot was verified against the release SHA-512 list and the extension against install-lab.sh. Available tools included Bash, Python with SQLite 3.54.1 and Pillow, ffmpeg, ImageMagick, glxinfo and vulkaninfo. No sqlite3 CLI required.

These results describe this Lenovo. [Stage 4C on the 155U](STAGE_04C_BENCHMARKS.md) remains the reference, including its 195.26 FPS uncapped, 59.99 synchronized, 79.65 at 2880 × 1800 and 59.947 sustained with 17.939 ms p95. Neither host is a software control for the other.

## A · existing five-view route

Existing graphical profile on v5, seed 158, Salish, 1024 m, 72°, Medium, full scale, Compatibility on XWayland. Each five-site row has 1200 timed intervals, 50 warm frames per view. FPS is frames per monotonic second. Times are nearest-rank process-loop intervals including waits. The initial headless sanity run overlapped the second process's untimed plan generation. No other graphical workload ran alongside these tests.

| Resolution and request | FPS | p50 ms | p95 | p99 | Max |
|---|---:|---:|---:|---:|---:|
| 1600 × 900 off | 45.47 | 22.00 | 29.91 | 31.00 | 33.11 |
| 1600 × 900 on | 43.55 | 23.45 | 33.26 | 33.80 | 40.71 |
| 1920 × 1080 off, fullscreen | 34.25 | 28.12 | 39.98 | 40.75 | 41.70 |

Uncapped 900p Medium ranged from 33.76 FPS at Creek to 61.29 at Shore. The same sweep with detail disabled averaged 46.13 FPS with a 667 ms outlier. Low and High physical detail gave 47.49 and 40.53. Order, cold paths and clock variation confound small differences. First mesh appeared at 1.66 s and settled entry at 12.44 s after starting production entry for the uncapped run. Synchronized entry took 8.67 s. Detail integration peaked at 38.71 ms and boulder placement at 19.78 ms in the first sweep. These maxima include initialization and quality changes.

The [native probe](../tests/rock_probe.gd) ran 845305, 845310, 158, 845306, 845643 and 845571, five 35³ generations per site and version. Mean LOD0 generation took 15.13 ms on v4 and 26.18 ms on v5 (+73%). V5 hybrid meshing averaged 2.58 ms for one build per site. No GPU inference follows from these synchronous CPU tests.

## Registry and navigation

One isolated headless run of [check.gd](../tests/world/check.gd). Times in **µs** unless marked. Static B/row is Godot's allocation delta after population including spatial dictionaries, excluding event heap and later activation. Lookup averages 100 queries of radius 50 m. Promote and demote time two whole interest passes, at origin then far outside. Full is the initial near count. Restore includes bin construction. Byte size is a binary snapshot without the clock.

| Rows | Init | B/row | Lookup | Full | Promote | Demote | Serialize | Bytes | Restore |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 164 | 242 | 5.52 | 17 | 262 | 187 | 11 | 2980 | 115 |
| 500 | 762 | 239 | 5.30 | 17 | 482 | 237 | 23 | 14580 | 495 |
| 1000 | 1417 | 205 | 5.66 | 17 | 902 | 297 | 32 | 29080 | 907 |
| 5000 | 5912 | 115 | 7.25 | 18 | 2441 | 678 | 95 | 145080 | 3745 |
| 10000 | 11443 | 92 | 11.37 | 21 | 4609 | 1326 | 174 | 290080 | 6727 |
| 25000 | 24098 | 72 | 15.40 | 38 | 10566 | 2772 | 756 | 725080 | 17787 |
| 50000 | 48087 | 71 | 28.07 | 69 | 20922 | 5424 | 1496 | 1450080 | 33458 |

Tick means cover 20 passes of cheap state/yaw work. Fixed cohorts rotate through the registry. Events include popping 64 due items and updating those rows. Route is a full pass of analytical interpolation over N evaluations. No visual, path search, physics or behavioral work is included.

| Rows | All µs | 64 µs | Up to 256 µs | Events µs | Route µs |
|---:|---:|---:|---:|---:|---:|
| 100 | 38 | 25 | 37 | 381 | 48 |
| 500 | 187 | 24 | 98 | 577 | 269 |
| 1000 | 361 | 23 | 95 | 618 | 437 |
| 5000 | 1801 | 23 | 92 | 780 | 2109 |
| 10000 | 3411 | 21 | 82 | 776 | 4056 |
| 25000 | 9593 | 22 | 88 | 898 | 10432 |
| 50000 | 16505 | 21 | 86 | 994 | 20506 |

At 50k the broad 1 km reclassification alone missed a frame. Use incremental cell differences and stagger transitions before increasing active areas. A small local query stayed cheap. A later isolated regression run measured 20.23 ms for the all-row tick, 29.51 ms for promotion and 40.50 ms for restoration at 50k. Treat these as operating ranges. On seed 158 the access graph had 2438 points and took 4.318 ms to build. 500 AStar2D requests returned 207700 total path points in 48.255 ms, about 97 µs/request. These are shared corridors with no route churn, local navmesh generation or avoidance.

## Storage sensitivity

[Probe](../tests/world/storage.py), one run on local Btrfs, SQLite FULL synchronous transactions and 1 KiB zero payloads with 100 updated to random bytes. Times in ms. Region reads 64 rows. Restore verifies the digest and copies back, scan reads every blob. OS caches and filesystem cloning can make copying unusually cheap. No forced cold cache, fsync of copied files, native compression, manifest publication or crash injection.

| Rows | MiB | Insert | Update 100 | Copy | Hash | Restore | Region | Scan |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1000 | 1.33 | 12.87 | 10.38 | 0.25 | 5.37 | 4.27 | 1.43 | 1.40 |
| 10000 | 13.17 | 69.38 | 13.19 | 1.78 | 44.76 | 35.06 | 1.78 | 11.85 |
| 100000 | 131.70 | 343.67 | 10.90 | 4.82 | 367.70 | 373.98 | 4.07 | 124.74 |

Even one complete digest exceeded a frame at 13 MiB. A small dirty transaction cost much less at large sizes. This supports a future incremental storage trial, without establishing the performance of a replacement.

## G · 30 minutes uninterrupted

`./tests/world/matrix.sh endurance` ran 11:59:30–12:29:49 Pacific including entry and exit, Compatibility 1600 × 900 Medium VSync requested. One timed window of **1800.006 seconds**, 77,160 frames, **42.867 FPS**, p50 **21.285**, p95 **34.594**, p99 **42.927**, max **274.320 ms**. There were 202 intervals above 50 ms. The worst began at 82 ms with 1377 queued jobs and 205 µs of lab work. Minute five also saw 245.083 ms. The other 28 one-minute maxima ranged from 48.829 to 92.094 ms. No timed segment was discarded. Native jobs and waits coincide with stalls but these counters cannot assign a cause.

The 50 km/h rig covered 24,999.85 horizontal meters over repeated passes through 40 distinct 64 m regions. This is repeated traversal, not 25 km of new land. **1237 of 77,160 center rays missed (1.60%)**, even though every sampled local meshing test succeeded. The rig deliberately proceeds without the normal player gate. No guarantee of safe vehicle collision follows. The adjacent-ray diagnostic was added only for the subsequent short speed sweeps.

* The simulation performed 35,999 ticks, 1,168,203 cheap state steps, 32,400 scheduled events, 7199 navigation requests and 431,688 bone pose updates. Two backlog observations, no deliberate tick drops and zero navigation deferrals. Work stops at the last frame start. The check did not simulate another tick after the measurement boundary.
* Full-rate interest ranged from 28 to 80 in five-second samples. There were 1340 full promotions, 474 demotions and nine robot appearance/release pairs. The original promotion counter includes re-entering after each restore because clearing the live dictionary also cleared a saved reference. Later sweeps preserve it by replacing the dictionary, with a new regression assertion. The original promotion total cannot be interpreted as unique crossings. The last sample had 29 full, 5 reduced, 56 regional, 352 distant and 638 abstract. Synthetic residency loaded 4040 cells and evicted 4015. At most 25 were resident.
* Timed lab main work averaged 0.499 ms, p95 1.790 ms and peak 59.399 ms. Included simulation averaged 0.308 ms/frame and pose and movement updates 0.065 ms. Path requests took 2.767 seconds total. The 29 synchronous checkpoint round trips consumed 1.027 s total, **35.4 ms each on average**. Godot process and physics monitors averaged 38.15 and 2.25 ms as sampled, not exclusive frame spans. Draws averaged 199.7 and primitives 359,158.
* 1792 in-window Linux samples reported AC throughout. Package temperature was 91–100 °C, median 97 °C. Process CPU averaged 300.6% of one logical core, including 54.0% on the main thread. Client render-engine activity was 82.6%. Five-second snapshots averaged 2.37 active native general workers with a peak of four. Native mesh blocks ranged 268–387 and data blocks 13,520–20,328. The per-frame queue peaked at 6095, with 1504 jobs still queued before teardown. Ground integration accumulated 485 s including entry, peak slice 58.70 ms. Rock placement accumulated 25.7 s, peak slice 19.48 ms. These timers include scheduling delays.
* RSS at five-minute marks from entry through completion was **389.5, 433.5, 437.9, 438.1, 444.4, 445.2, 446.1 MiB**. Growth slowed to 1.6 MiB in the last ten minutes. This includes retained timing arrays. Resource monitor stayed at 65. At exit RSS was 430.1 MiB with no extension jobs, used voxel bytes or live blocks and 25.2 MiB of retained voxel pool. These observations cannot rule out slow leaks or predict unique exploration.

## Combined lab cases

Use [the lab guide](WORLD_BENCHMARK_LAB.md) for exact proxy definitions. One 15 s sample each after 70 warm frames, uncapped request, 1600 × 900 Medium Compatibility XWayland, including normal detail arrival. A here uses the **lab harbor pan**, distinct from the preceding five-site baseline. G uses the 50 km/h sweep. H increases several quantities together.

| Case | FPS | p50 ms | p95 | p99 | Max | Mean draws | Primitives, k |
|---|---:|---:|---:|---:|---:|---:|---:|
| A natural | 54.51 | 18.34 | 20.15 | 26.03 | 28.90 | 174 | 351 |
| B forest | 47.95 | 20.83 | 23.41 | 26.83 | 29.93 | 186 | 1612 |
| C rural | 93.73 | 10.72 | 11.79 | 13.60 | 28.27 | 286 | 527 |
| D village | 94.14 | 10.66 | 11.77 | 12.78 | 15.34 | 541 | 678 |
| E harbor | 81.38 | 12.25 | 14.33 | 16.55 | 27.36 | 755 | 912 |
| F interior | 50.48 | 20.09 | 21.61 | 22.78 | 27.33 | 1862 | 501 |
| G traversal | 43.60 | 21.51 | 31.99 | 48.80 | 245.97 | 181 | 350 |
| H 130 proxies | 79.98 | 12.46 | 14.61 | 16.22 | 24.64 | 823 | 957 |
| H 245 proxies | 69.26 | 14.29 | 17.05 | 19.65 | 29.10 | 1050 | 1420 |
| H 475 proxies | 54.59 | 17.82 | 22.16 | 24.28 | 32.31 | 1513 | 2335 |

H keeps 5150 mobile records, 100,000 household records, 60 shells and 15 vessels. The three steps submit 50/100/200 skinned people, 20/40/80 each of animals and machines, 25/50/100 vehicles and 150/300/600 trees. Only the first step met p95. These are submitted proxies, including culled instances. No complete inhabited world was measured.

| Case | Lab main µs | Included sim µs | Included animation and motion µs | Main CPU % | Process CPU % | Render engine % | Peak RSS MiB |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | 70 | 40 | 8 | 34 | 56 | 93 | 383 |
| B | 287 | 258 | 9 | 33 | 54 | 95 | 447 |
| C | 229 | 146 | 66 | 50 | 81 | 93 | 414 |
| D | 198 | 104 | 80 | 46 | 74 | 94 | 417 |
| E | 309 | 138 | 156 | 52 | 86 | 91 | 417 |
| F | 183 | 142 | 28 | 47 | 88 | 95 | 454 |
| G 50 | 635 | 370 | 86 | 55 | 323 | 88 | 403 |
| H 130 | 471 | 300 | 156 | 52 | 85 | 89 | 417 |
| H 245 | 643 | 352 | 276 | 55 | 87 | 89 | 417 |
| H 475 | 930 | 437 | 479 | 55 | 91 | 89 | 422 |

CPU percentages use a logical core as 100%. Approximate in-window render activity uses the i915 DRM client render-engine nanosecond counter, deduplicated across file descriptors. It includes all work on that engine. Lab main is instrumentation around the added systems, excluding Godot scene processing, physics and draw submission. Idle A still pays loop, monitor and camera costs. RSS here is sampled every five seconds. None of these measurements identifies individual GPU passes, driver stalls, audio time or an exclusive rendering thread.

### Controls and interpretation

B with opaque crowns gave 49.39 FPS and 22.74 ms p95 versus cutout 47.95 and 23.41. B with added shadows disabled gave 49.95 and 22.23. The first comparison changes discard and ensuing pixel visibility together. It measures a foliage-like workload, not an overdraw factor. E with frozen motion and pose updates gave 82.45 FPS, 13.46 ms p95 and 6 µs animation and motion work per frame. E without skeletons gave 79.33 FPS, 14.25 ms p95 and 135 µs. The normal moving and posing E measured 156 µs. Small throughput differences do not identify skinning cost reliably. A real rig and layered animation remain untested.

The empty staging floor control (`A platform=1`) reached **99.13 FPS**, 11.59 ms p95 and 179 draws. The same camera over the exposed beach gave 54.51 FPS. Captures show the floor hides much of the detailed shore, so use the staged control when assessing C–E. Against that control the mean interval increased about 0.58 ms for C, 0.53 ms for D and 2.20 ms for E. These differences include changed occlusion and all added CPU and rendering work. They are not marginal production asset costs.

E with stationary actors and active skeleton updates reached 84.70 FPS, 13.42 ms p95 and 22 µs per frame of animation and motion work. E without visible movers reached 101.23 FPS, 10.98 ms p95 and 525 draws. F without the four local lights including one shadow caster reached **93.38 FPS**, 12.46 ms p95 and 1081 draws. The lit fixture took about 9.1 ms longer per mean frame. Light and shadow passes changed together. Test them independently before assigning a cost per light.

### Speed sweep

Same 15-second duration and settings starting at the first Village waypoint. Shorter distances cover fewer cells and different views. Each includes a synchronous save/restore at ten seconds. Peak jobs are summed native counters across stages, without a byte quota.

| km/h | m | FPS | p50 ms | p95 | p99 | Max | Misses / probes | Peak jobs | Cells in / out |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 20.8 | 39.92 | 24.25 | 26.74 | 32.48 | 345.32 | 0 / 599 | 2040 | 25 / 0 |
| 15 | 62.5 | 40.76 | 23.60 | 28.61 | 35.79 | 394.61 | 4 / 612 | 3057 | 35 / 10 |
| 30 | 124.8 | 42.10 | 22.09 | 30.63 | 41.16 | 379.34 | 4 / 632 | 4147 | 45 / 20 |
| 50 | 208.3 | 43.60 | 21.51 | 31.99 | 48.80 | 245.97 | 8 / 655 | 3433 | 55 / 35 |
| 80 | 333.0 | 42.45 | 21.50 | 33.97 | 49.15 | 289.22 | 6 / 637 | 4444 | 75 / 50 |

Zero unmeshed samples. Each of 22 center failures had at least one hit at XZ ±(0.05,0.05) m. Failures near X 1332.6–1333, Z 416 and X 1323.1–1323.5, Z 408 recurred at multiple speeds. Those Z values are exact data-block boundaries. Investigate ray/triangle edges with stationary probes, continuous wheel sweeps and physical capsules before attributing misses to streaming. The native queue varied substantially but showed no sustained runaway in the tested envelope. Rapid turns and startup tails remain important.

## Renderer and display sensitivity

Same lab pan and seed. Compatibility uses OpenGL, Mobile and Forward+ use hardware Vulkan. Sizes verified from each window. VSync is a request. The table reports frames presented to the process loop, without a display latency or image parity claim.

| Case | Renderer | Resolution | Sync | FPS | p50 ms | p95 | p99 | Max |
|---|---|---|---|---:|---:|---:|---:|---:|
| A | Compatibility | 1600 × 900 | Off | 54.51 | 18.34 | 20.15 | 26.03 | 28.90 |
| A | Compatibility | 1600 × 900 | On | 53.25 | 16.76 | 33.49 | 34.32 | 38.57 |
| A | Compatibility | 1920 × 1080 | Off | 44.04 | 22.65 | 24.78 | 27.34 | 30.69 |
| A | Mobile | 1600 × 900 | Off | 54.28 | 18.29 | 20.13 | 25.44 | 29.78 |
| A | Forward+ | 1600 × 900 | Off | 41.73 | 24.15 | 26.19 | 26.91 | 28.25 |
| E | Compatibility | 1600 × 900 | Off | 81.38 | 12.25 | 14.33 | 16.55 | 27.36 |
| E | Compatibility | 1600 × 900 | On | 59.62 | 16.69 | 18.02 | 20.38 | 32.32 |
| E | Compatibility | 1920 × 1080 | Off | 73.30 | 13.66 | 14.84 | 15.56 | 16.78 |
| E | Mobile | 1600 × 900 | Off | 37.47 | 26.67 | 28.40 | 29.22 | 32.10 |
| E | Forward+ | 1600 × 900 | Off | 53.58 | 18.65 | 20.76 | 22.05 | 28.38 |

Small differences are inconclusive. These are single passes under variable thermal conditions, with no identical per-pass GPU workload guarantee across rendering methods. Native sweeps used fullscreen. No renderer setting changed in the project.

## Reproduction and failed cases

Use the [lab commands](WORLD_BENCHMARK_LAB.md) with default duration. The calibration G run of 14 s was separate from the 30-minute sample. Earlier concurrent development checks are excluded from the isolated headless table. The 900p baselines were completed before the legacy detail stress assertion. At density 10 the original fixture still had six queued cells and one pending job after 2400 frames. That stress attempt failed and the wrapper skipped native. Only that condition now permits 4800 frames. The separate rerun reached all 49 cells, 10,332 instances, no queued work and 30.24 FPS at Sand. The distinct all-in-view 20,000-piece fixture gave 25.60 FPS. Native was run separately. Neither fixture predicts forest cost.

```sh
SIZE=1920x1080 ROCKS=1 ./tests/details.sh profile
./run.sh --headless -s tests/rock_probe.gd -- 845305 845310 158 845306 845643 845571
ROCKS=1 TAG=-4c1 ./tests/art.sh detail_stress 0 --disable-vsync
ROCKS=1 TAG=-4c1 ./tests/art.sh detail_native 0 --fullscreen --resolution 1920x1080 --disable-vsync
python3 tests/world/lab.py D --wayland --cycles 2 --seconds 8
```

The repeated Wayland D trial ran with VSync requested at 1600 × 900. Two eight-second samples gave 39.31 / 36.36 FPS, p95 33.96 / 35.98 ms and exit RSS 581.2 / 582.2 MiB. Both released the synthetic scene, registry, native tasks and live voxel blocks. This lifecycle check uses a different backend and duration from the XWayland D row. The high RSS and pacing difference warrant a matched backend investigation.

Raw exports stay under ignored `benchmarks/world/`. In this session the isolated data check was `test-1798747127685876446.jsonl` and the long run `G-1798747171029171857.jsonl`. The scenario, speed, display and control transcripts give exact filenames. The matrix uses fresh worlds and independent processes except the deliberate repeated visit. Results are single runs with variable arrival times and thermals. Reserve additional time for cold driver and shader compilation.


### Graphical rock regression

`TAG=-4c1 ./tests/rocks.sh --disable-vsync` reached the first landing in 14.77 s, then timed out at the 160 s process limit before the near-cliff snapshot. The cause was not instrumented. Do not count that attempt as a pass. `TAG=-4c1-capped ./tests/rocks.sh --max-fps 24` completed both processes and restored the exact edited snapshot of 12 nearby rocks. The headless fixture restored its own 13. The final landing centers differed by one horizontal meter, and both hit the same rock slot (758, −821). The capped run establishes correctness in that configuration only. Preserve the uncapped failure for the relocation investigation.
