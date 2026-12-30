# Stage 4A.1 · graphical measurements

Fedora 45 KDE, Core Ultra 7 155U, integrated Intel Graphics MTL, Mesa 26.3.2, Godot 4.8 stable standard 6b1d9928d, pinned Voxel Tools, Compatibility OpenGL 4.6. Timings use XWayland at 1600 × 900, full scale, Medium, 72° vertical FOV and default art quality 2. The primary run uses VSync. FPS counts engine frames divided by elapsed monotonic time. Nearest-rank process intervals include CPU, driver, scheduler and presentation waits. None of these are isolated GPU timings.

## Uninterrupted traversal

December 28, 2026 from 10:44:35 to 11:14:45 PST including loading and exit. The same [seed 158 route](../tests/island_route.gd) as [Stage 4A Detailed Voxel](STAGE_04A_BENCHMARKS.md) ran for 1,800 seconds. Automatic steering responds to collision. The endpoints of individual walks can differ. The final six minutes fly the LOD path, sweeping both east and west over the coast. Dedicated fixed and moving horizon checks are separate.

| Salish phase | Frames | FPS | P50 ms | P95 ms | P99 ms | Worst ms |
|---|---:|---:|---:|---:|---:|---:|
| Walk | 22,427 | 60.00 | 16.673 | 17.855 | 18.540 | 24.586 |
| Sprint | 54,567 | 60.00 | 16.677 | 17.955 | 18.744 | 24.553 |
| Ascent | 7,040 | 60.00 | 16.669 | 17.795 | 18.559 | 27.517 |
| Developer move and loading | 2,219 | 59.30 | 16.689 | 17.672 | 18.748 | 203.920 |
| Dig and follow-up | 119 | 59.53 | 16.753 | 17.997 | 19.113 | 47.607 |
| Combined ground | 86,372 | 59.98 | 16.675 | 17.914 | 18.674 | 203.920 |
| Flight | 21,598 | 59.99 | 16.665 | 17.528 | 17.934 | 83.397 |
| **Overall** | **107,970** | **59.98** | **16.673** | **17.835** | **18.567** | **203.920** |
| Stage 4A overall | 107,968 | 59.98 | 16.654 | 17.861 | 18.563 | 202.832 |

The synchronized average met the approximate 60 FPS goal. P95 exceeded 16.67 ms by 1.165 ms. The small differences from 4A do not establish a statistically reliable improvement. No walk, sprint or ascent interval exceeded 32 ms. Prior walk and sprint maxima were 33.532 and 28.110 ms.

The walker covered 8,594 m and reached the summit at 117.33 s. Ten controlled site requests included Creek, Pond, Wetland, Outlet, Seasonal, Spring, Bluff, Valley, Meadow and Harbor. Support diagnostics counted 812 wet frames, 1,038 loading frames, no missing support and no unmeshed ground. The largest falling gap was 1.62 m. At 684 s the brush reported 32.90 ms and the changed collision appeared after 79.19 ms. The 4A edit measured 27.46 and 81.60 ms respectively.

RSS before planning was 260,620 KiB, maximum observed HWM 434,584 KiB, exit RSS 418,280 KiB. **169.9 MiB incremental**, compared with 170.6 MiB previously. These are process-wide readings including the retained cove, allocator pools and timers. Used voxel bytes and queued work returned to zero. All 122 supply samples reported Balanced, discharging and AC offline. The battery dropped from 29.571 to 24.190 Wh over 1,810 s, about 10.7 W whole-system average. Battery energy cannot isolate terrain or GPU power.

### Relocation attribution

Thirteen frames exceeded 32 ms. Eleven fell in relocation windows, one at the dig and one at flight entry. At 725.214 s the move to Seasonal removed 376 meshes and 16,639 data blocks while the queue increased by 20,828 jobs, including 20,494 streaming tasks. There were 22 draws. Stage 4A recorded 20,790 new jobs, 20,489 streaming tasks and 35 draws at 725.219 s. The correspondence across two shaders points to the move and streaming workload. The burst also follows the first edit in both runs. End-of-frame counters alone cannot identify the blocking function.

An additional four-entry XWayland replay moved from the cut area via the 720 s trace location to Seasonal. Each case started the jump with 389 meshes and 17,232 data blocks. In order, the longest intervals were 61.177 ms without a dig, 55.726 and 53.949 ms with a dig, and 53.477 ms without. Each peak had over 20,000 streaming jobs. A recent edit and large queue are insufficient to reproduce the full 204 ms stall reliably. This replay does not include twelve minutes of accumulated streaming history or the exact departure pose. Instrument native block destruction, stream synchronization and main-thread integration before changing clipbox behavior.

## Angular measurements

[Gallery](STAGE_04A1_VISUAL_COMPARISON.md) · [Technical design](DISTANT_MAINLAND.md)

The default lookup has a 90° bearing, 96° support and 2.7° height limit before edge softening. The [pixel check](../tests/salish_gallery.py) compares the east-facing disabled and default PNGs in the sky strip at rows 335–399, above the sea. It reports pixels darkened by at least three 8-bit grayscale levels. Inverse perspective accounts for the 0.08 rad downward pitch and off-axis projection. Median height uses the highest detected pixel per affected column. Contrast is a difference on the encoded image, independent of display calibration.

| Beach | Detected bearing | Median / highest elevation | Mean / maximum difference out of 255 |
|---|---|---|---|
| 158 | 47.26–133.76° | 1.34° / 2.69° | 12.48 / 23 |
| 845305 | 48.53–132.74° | 1.58° / 2.66° | 13.76 / 23 |
| 845530 | 47.21–133.03° | 1.44° / 2.72° | 13.43 / 23 |

Mean affected contrast is about 5% of the full code range. Wide edges are deliberately below threshold. On 158 a 92 × 23 pixel hill patch in the valley had zero change when enabling the mainland. In the same directions above the ridge the maximum was 22 levels. The neighboring sky in the valley also changed. The east-coast west-facing comparison had mean absolute channel error below 0.001 levels.

The motion check samples 1,127 fixed world directions against the 72° beach image. During 90 frames the camera moves 2 m laterally, 1 m forward, lifts by up to 0.52 m and turns 20°. Mean absolute differences across six checks were 0.50–0.75 levels. At 55° and 100° they were 0.61 and 0.94. This supports a world-locked silhouette within resampling error. The test does not simulate atmospheric changes.

## Matched camera throughput

December 29. The same 240 samples after 50 warm-up frames at each of Close, Shore, Creek, Summit and Cliff give 1,200 intervals per style per sync setting. The benchmark holds the viewer in place within a sweep. Capture readback and image encoding are excluded. Camera sequences and render counters matched across styles. The original Shore outlier recurred in both passes. No Salish sweep exceeded 20 ms.

| Treatment | Sync FPS | P50 / P95 / P99 / max ms | Uncapped FPS | P50 / P95 / P99 / max ms |
|---|---:|---|---:|---|
| Original | 59.75 | 16.662 / 17.539 / 17.862 / 110.090 | 313.24 | 2.994 / 4.404 / 4.747 / 124.215 |
| Natural | 60.00 | 16.667 / 17.449 / 17.807 / 18.213 | 302.92 | 3.184 / 4.597 / 4.978 / 6.053 |
| Storybook | 59.99 | 16.679 / 17.436 / 17.783 / 18.020 | 303.88 | 3.188 / 4.648 / 5.024 / 6.386 |
| Detailed Voxel | 60.00 | 16.673 / 17.366 / 17.828 / 18.295 | 292.85 | 3.303 / 4.789 / 5.206 / 6.066 |
| Painterly | 59.99 | 16.670 / 17.407 / 17.763 / 18.334 | 297.25 | 3.275 / 4.644 / 5.039 / 6.514 |
| **Salish** | **60.00** | 16.667 / 17.430 / 17.769 / 18.220 | **275.87** | 3.519 / 5.083 / 5.473 / 6.182 |

Salish costs about 0.21 ms more per uncapped mean frame than Detailed Voxel and 0.26 ms more than Painterly in this replay. That covers the entire style, including the multidirectional wash. The historical Stage 4A Detailed Voxel replay recorded 268.89 FPS. Use the same-session rows for relative comparisons. Run order and thermals matter at this scale. The measured throughput leaves room for more experiments on settled ground. It cannot guarantee the future cost of vegetation, shadows or buildings.

### Cost of the mainland

At Shore, look east and move and turn along a repeated path with sync off. Warm up for 60 frames and record 600 frames per pass in order off, on, on, off, on, off, off, on. Only visibility changes. Each state contributes 2,400 samples. The endpoint counters in all eight passes were 137 draws, 267,410 primitives and 21,077,366 bytes of reported texture memory. The once-per-visit lookup adds 6 KiB of texels and stays resident in both cases. The sky uses no additional draw call. Total driver storage for the feature alone is unknown.

| Visibility | FPS | Mean ms | P50 | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|---:|
| 0 | 355.06 | 2.816 | 2.766 | 3.438 | 3.754 | 4.438 |
| 0.8 | 348.02 | 2.873 | 2.809 | 3.454 | 3.760 | 5.972 |

The observed mean difference was **+0.057 ms**. Individual off passes ranged from 349.5 to 367.5 FPS and on passes from 343.3 to 356.0 FPS. The overlap precludes interpreting that small difference as a precise GPU cost. Disabling the lookup leaves the Salish sky, sea ramp, uniforms and branch check in place.

### First use and warm changes

The switch harness settles Original first at Shore, then selects Salish, skips six initial switches and times another 100 across all six styles. The 18 power samples across the paired and switching tests were Balanced on battery. The following table reports median / P95 / P99 / worst in milliseconds. The post-draw wait includes presentation and scheduling. The timed operations exclude the panel and preference I/O.

| Cache at launch | First submission / first through draw | Warm submission | Warm through draw |
|---|---|---|---|
| Existing | 12.938 / 224.499 | 0.293 / 11.901 / 12.299 / 12.306 | 16.318 / 17.905 / 18.341 / 18.345 |
| Isolated empty cache directories | 9.328 / 1,488.409 | 0.293 / 11.995 / 12.892 / 12.924 | 16.299 / 17.935 / 19.332 / 19.371 |

The original 1.217 s first-use problem remains. Cold switching took about 0.272 s longer here, with almost all time after the material update. This is consistent with first-draw shader and driver work. We lack an isolated compilation timer. Starting directly in Salish moves first use into the loading gate. On the sustained entry the first nonempty mesh count arrived after 755 ms and prepared settlement after **2.388 s** including 14 extra physics ticks. Presentation setup accounted for 18.1 ms within 609.4 ms of scene integration. Stage 4A reported 2.090 s prepared. The current graph alone took 482.2 ms versus 254.4 ms then. These single launches do not isolate a style regression. The initial 158 preview took 2,778 ms for planning and 99 ms for chart drawing.

After the first switch RSS held at 389,688 KiB in the existing-cache run and 516,744 KiB in the isolated-cache run through switch 106. Replacing the original volume material incurs a larger update across blocks than changing shared art controls.

### Twenty visits

The graphical cycle test expanded compacted plans 155–174, selected successive styles modulo six, verified walking support and dry feet, and returned to the menu after each. A weak reference to each Presentation cleared. All native queues and used voxel bytes drained. Median integration was 289.9 ms, lab setup and selection 12.1 ms, first mesh count 511.9 ms from entry and prepared settlement 2.033 s. Entry intervals start after expansion. The starting RSS was 259.4 MiB. The largest recorded high-water reading was 451.2 MiB. Post-exit RSS after 1, 5, 10, 15 and 20 visits was 344.0, 414.3, 415.3, 408.3 and 417.3 MiB respectively. The prior Stage 4A twentieth exit was 438.0 MiB. Pools and driver allocations remain resident. This short series cannot exclude a slower leak.

### Preview and regression checks

A separate sequential CPU replay on December 29 covered automatic keys 845350–845369. All 20 charts matched their archived pixels. Planning plus chart drawing measured 2.209 s median, 3.357 s interpolated P95 and 1.557–3.383 s range. The same 20 rows in the [4A](STAGE_04A_BENCHMARKS.md) 100-seed log measured 2.384 s median and 3.776 s P95. Both endpoints of this replay reported Balanced on battery. The visual treatment does not run in the planner. A smaller subset, different warm-up and machine state limit comparison. These timings provide no evidence about GPU rendering.

The separate, uncapped Cedar Cove regression used a 5 s warm-up and 15 s circuit with 272,528 primitives at entry. Compatibility recorded 515.24 FPS and 2.30 ms P95, Mobile 351.94 and 3.61 ms, Forward+ 308.73 and 3.88 ms. The synthetic test and Terrain Lab passed their graphical and headless suites. Island checks passed in XWayland and native Wayland, including exercise of F8 and clean process exit. No shader warnings or unsupported feature messages appeared in the completed runs.

### Cold direct entry and west coast control

A separate launch into Salish with empty temporary Godot user and cache directories and an isolated Mesa cache reached its first mesh count at 0.965 s and prepared settlement at 3.280 s. The first 15 s route recorded a 21.35 ms maximum over 600 walking intervals. The sole frame above 32 ms was the dig. This observation covers initial play on seed 158. It cannot rule out later first-use stalls on other terrain or driver configurations.

The three west-coast checks compared the same 64-pixel-high horizon strip at bearing 270°. With the default east configuration its grayscale pixels exactly matched the disabled sky. Turning the bearing to 270° as a positive control changed the strips by 2.15, 2.70 and 2.26 levels on average across their entire width. The seed 158 Shore headland patch changed at most one level while the neighboring skyline changed up to 23.

## Reproduction

Run the graphical tools sequentially. The test launchers use disposable data homes. The [gallery page](STAGE_04A1_VISUAL_COMPARISON.md) contains the capture commands.

```bash
TAG=-a1 ./tests/art_benchmark.sh 1800 5
./tests/art_benchmark.sh profile
TAG=-a1 ./tests/art.sh relocation 0
TAG=-a1 ./tests/art.sh cycles 0
TAG=-a1 ./tests/art.sh check 0 --headless
TAG=-a1-x11 ./tests/art.sh check 0
TAG=-a1-wayland2 ./tests/art.sh check 0 --display-driver wayland --resolution 840x470
TAG=-a1 ./tests/art.sh legacy 0 --headless
./run.sh --headless -s tests/character_survey.gd -- 845350 20 timing
(
    cache=$(mktemp -d)
    trap 'rm -rf -- "$cache"' EXIT
    TAG=-a1-cold XDG_CACHE_HOME="$cache" MESA_SHADER_CACHE_DIR="$cache" ./tests/art.sh 15 5
)
```

Local evidence is under `benchmarks/art/` in the files containing `-a1`, including `1800-5-a1.log` and `power-1800-a1.csv`. See also `benchmarks/salish/` for `profile-power.csv`, `paired.log`, `preview.log`, `pixels.log`, `headless.log`, `graphical.log` and `cold.log`. The early harness parse failure was corrected before repeating the horizon study. Native Wayland was repeated to verify exit status after the original wrapper ended without recording one. Logs, cache and source PNGs remain local.
