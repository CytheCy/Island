# Stage 4C measurements

## Host and method

December 30–31, 2026 on the ASUS Zenbook S 13 UX5304MA, Fedora 45 KDE Plasma Wayland, kernel 7.3.11-300.fc45.x86_64. Core Ultra 7 155U, 12 cores and 14 logical processors, 30 GiB shared memory, Intel MTL integrated graphics. Godot 4.8.stable.official.6b1d9928d and pinned Voxel Tools 1.7x ran Compatibility through XWayland, direct OpenGL 4.6 on Mesa 26.3.2. The eDP panel was set to 2880 × 1800 at 60 Hz, 190% desktop scale. The game reported a 1600 × 900 X11 viewport in windowed runs and 2880 × 1800 fullscreen for native sweeps. The platform profile was Balanced.

The existing benchmark moves the camera at Close, Shore, Creek, Summit and Cliff on seed 158 with 72° FOV, full render scale, Salish and a 1,024 m viewer. Each condition gets 50 warm frames followed by 240 timed intervals per site after placement settles. Each five-view row has 1,200 intervals. Percentiles use nearest rank. FPS counts process frames per monotonic second, including presentation and scheduling. Neither the frame intervals nor Godot's draw counters isolate GPU time. This is one pass per condition.

### Fresh baseline before edits

The unmodified Stage 4B.1 checkout was measured on battery before changing the field. The earlier [archived measurements](STAGE_04B1_BENCHMARKS.md) are context only. Medium in this run gave the following results.

| Condition | FPS | P50 ms | P95 ms | P99 ms | Max ms |
|---|---:|---:|---:|---:|---:|
| 1600 × 900, uncapped | 212.05 | 4.710 | 6.203 | 6.513 | 7.106 |
| 1600 × 900, VSync | 60.00 | 16.667 | 17.500 | 17.947 | 18.459 |
| 2880 × 1800, uncapped | 90.82 | 10.120 | 15.374 | 16.058 | 16.888 |
| 20,000 small objects, uncapped | 119.58 | 8.281 | 9.078 | 9.791 | 9.882 |

## Native terrain work

[The probe](../tests/rock_probe.gd) used the same six cliff anchors and generated the same 35³ buffer five times per version and LOD. The table averages the six per-site means. Each mesher timing is one synchronous build per site, excluding face enumeration. These are CPU microbenchmarks on an otherwise idle machine. They do not measure the wall time of a background production block or GPU performance.

| LOD | v4 generation ms | v5 generation ms | v4 / v5 full mesh ms | v4 / v5 hybrid mesh ms | v4 / v5 mean hybrid triangles |
|---|---:|---:|---:|---:|---:|
| 0 | 6.061 | 10.622 | 0.647 / 0.641 | 1.369 / 1.350 | 1,660 / 1,697 |
| 1 | 6.476 | 10.929 | 0.643 / 0.679 | 1.474 / 1.526 | 1,642 / 1,688 |
| 2 | 6.478 | 10.480 | 0.759 / 0.771 | 1.594 / 1.586 | 3,048 / 3,234 |
| 3 | 6.588 | 10.527 | 0.732 / 0.751 | 1.528 / 1.580 | 2,576 / 2,586 |

LOD0 generation took about 75% longer for these nonuniform buffers. The new graph carries three noise evaluations, transformed coordinates, two more maps and additional scalar operations. Meshing times changed much less. Coarse LOD3 retained more abrupt differences. See [the field report](STAGE_04C_REPORT.md) for the repetition test.

## Editing and restoration

In the graphical two-process case on 845305, the first entry took 3.494 s after planning, including the settle delay and placement drain. A 2 m dig took 11.155 ms of editor work before support notifications. The save barrier took 123.575 ms. Restored entry took 3.541 s including loading, stabilization and support. The headland had 92 accepted nodes and 11 active owners on arrival. After the edit the reader loaded 91 nodes and 10 owners. The 16 m identity comparison matched 13 remaining rocks. At the busiest first integration the measured slice reached 16.35 ms. This exceeds the soft 0.9 ms work budget, which is checked between cells and cannot preempt a cell or a first-use hull build.

## Uninterrupted graphical traversal

The successful run started at 04:56:43 Pacific on December 31 and returned at 05:26:54, including startup and teardown. The in-game clock measured 1,800 continuous seconds. All 122 power samples showed AC connected and Balanced. A previous interrupted launch was discarded. The successful process used Medium with VSync and the normal 1600 × 900 window. No other graphical test ran alongside it.

| Segment | Frames | FPS | P50 ms | P95 ms | P99 ms | Max ms |
|---|---:|---:|---:|---:|---:|---:|
| Entire route | 107,904 | 59.947 | 16.665 | 17.939 | 18.813 | 48.632 |
| First 24 minutes | 86,307 | 59.935 | 16.666 | 18.068 | 18.914 | 48.632 |
| Walking | 21,908 | 59.950 | 16.660 | 18.015 | 18.879 | 48.632 |
| Sprint | 53,095 | 59.962 | 16.663 | 18.096 | 18.907 | 36.128 |
| Approach | 7,023 | 59.689 | 16.695 | 18.109 | 19.110 | 35.790 |
| Developer movement | 4,161 | 59.941 | 16.678 | 17.857 | 19.004 | 30.304 |
| Standard edit window | 120 | 60.017 | 16.722 | 18.164 | 18.840 | 24.656 |
| Flight | 21,597 | 59.991 | 16.663 | 17.261 | 17.539 | 33.120 |

The five ground categories partition the first 24 minutes. Developer movement covers loading and the two-second relocation window. The additional overhang and boulder drill was inserted at 235 s. Its jump and edit use the active ground category. The standard edit window refers to the later cut at 684 s.

The capsule covered 8,388.29 m excluding large displacement steps. It reached the summit approach, walked under a shelf, landed a commanded boulder jump, cut support and reversed and reapplied that edit. The ordinary route required zero automatic unsticking jumps and logged no stationary windows. Its 13 site requests covered Creek, Pond, Wetland, Outlet, Seasonal, Spring, Bluff, Valley, Meadow, Harbor, DrySlope, Sand and Gravel. A requested site can trigger shore recovery. For example, the Pond request was followed by a position near the harbor. The camera flight crossed the island at high speed.

The terrain-only support diagnostic counted 1,586 airborne physics samples, 985 on steep ground. It found no missing rays, unmeshed support or samples below terrain. The largest gap was 3.38 m. Airborne samples include normal falling, jumps and rock contact. A separate layer-3 ray verified the jump landing. The headland dig took 18.613 ms of editor CPU. At 684 s the second dig took 16.525 ms and the downward ray first detected new collision 65.745 ms after submission. Undo succeeded at 684.529 s and redo at 686.180 s.

### Slow intervals

Seven walking, 16 sprinting and 25 climbing intervals exceeded 32 ms. All seven walking events coincided with changes in the terrain block or job counters. Four clustered at 251.37–251.82 s during movement following the cliff excavation. The 48.632 ms interval reported 308 pending mesh tasks, five main-thread tasks, four more mesh blocks and 22 fewer jobs, with 136 draws. Another cluster appeared at 751 s. Nine sprint and 16 climbing outliers also changed the block or job counters. Other intervals near 33 ms occurred without a change. The pattern is consistent with bursts of remeshing and missed presentation intervals. The counters cannot uniquely attribute a stall to a specific thread or the driver. The worst ordinary interval is included in the results.

### Work and memory

The 144 regular ground samples at 10 s intervals averaged 163.4 draw calls, 316,849 primitives, 22.8 resident rocks and 2.27 active collision owners. Their maxima were 235 draws, 487,397 primitives, 85 residents and 15 owners. An extra sample during the drill reached 87 residents. Resident includes culled and buried instances. At 1,440 s the stream had made 2,931 placements and spent 3,727.91 ms in cell integration, including contact verification, first-use meshes and some collision work. The highest measured slice was 5.64 ms. Cumulative activation and deactivation inside the distance update took 22.94 ms. This counter excludes owner destruction during eviction and the physics solver. It overlaps integration. Picking sites continued during flight even though no new rocks were accepted. Total integration reached 9,357.11 ms. Avoiding those high-altitude retries is a useful performance follow-up.

| Seconds | 0 | 300 | 600 | 900 | 1,200 | 1,500 | 1,800 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Process RSS MiB | 407.58 | 457.38 | 487.35 | 494.54 | 494.73 | 497.80 | 498.02 |

The initial process reading before planning was 257.59 MiB. The largest sampled high-water reading was 498.02 MiB, about 240.43 MiB above that reading for the whole visit. Texture memory reported 44.07 MiB. Shared graphics memory cannot simply be added to RSS. The process measurements are consistent with the terrain target below 1 GiB but cannot certify every driver allocation. The queue briefly peaked at 20,823 jobs. At exit all extension task counts and used voxel blocks were zero. The allocator retained about 64.92 MiB of voxel pool capacity.

## Matched AC sweeps

After resuming on AC, both the final Stage 4C profile and a separate unchanged checkout of `3db3363` ran sequentially with the same launchers, resolution, Balanced setting and panel. AC sampling continued through both profiles. The v4 and v5 plans share the same sites, with surface-relative eye heights where required. The 4B.1 profile fixes the terrain material quality at Medium. Low, Medium and High here select the physical ground-detail setting and the corresponding v5 rock complexity cap. The separate full quality test below changes the entire game preset.

| Condition | 4B.1 FPS | 4C FPS | 4B.1 P50 / P95 / P99 ms | 4C P50 / P95 / P99 ms | Max ms, 4B.1 / 4C |
|---|---:|---:|---|---|---|
| 900p uncapped, ground objects off | 183.67 | 189.98 | 5.196 / 7.585 / 8.551 | 4.817 / 8.531 / 9.746 | 78.267 / 48.089 |
| 900p uncapped, Low | 199.94 | 205.86 | 4.872 / 6.973 / 7.604 | 4.630 / 6.730 / 7.489 | 8.575 / 8.817 |
| 900p uncapped, Medium | 190.53 | 195.26 | 5.020 / 7.229 / 7.881 | 4.863 / 7.103 / 7.781 | 9.162 / 8.245 |
| 900p uncapped, High | 170.65 | 168.03 | 5.768 / 7.599 / 8.360 | 5.709 / 7.807 / 8.413 | 9.474 / 9.823 |
| 900p VSync, Low | 59.98 | 59.40 | 16.674 / 17.244 / 17.573 | 16.668 / 17.370 / 17.994 | 19.210 / 49.858 |
| 900p VSync, Medium | 60.00 | 59.99 | 16.656 / 17.264 / 17.527 | 16.673 / 17.376 / 17.688 | 17.773 / 18.894 |
| 900p VSync, High | 60.00 | 60.00 | 16.673 / 17.205 / 17.422 | 16.650 / 17.346 / 17.796 | 17.629 / 19.250 |
| 1800p uncapped, Low | 85.33 | 80.69 | 10.792 / 16.368 / 17.356 | 11.695 / 16.862 / 17.925 | 17.998 / 18.292 |
| 1800p uncapped, Medium | 83.09 | 79.65 | 11.181 / 16.699 / 17.817 | 11.740 / 17.147 / 18.385 | 18.398 / 18.907 |
| 1800p uncapped, High | 79.13 | 75.30 | 11.632 / 17.084 / 18.133 | 12.354 / 18.142 / 19.225 | 19.025 / 20.677 |
| 20,000 small objects, 900p | 124.48 | 125.13 | 7.887 / 9.314 / 9.916 | 7.868 / 9.119 / 9.423 | 10.051 / 10.237 |

Medium uncapped retained **102.5% at 900p and 95.9% at 1800p**. Both cleared the 85% objective on this machine. These single runs do not establish a speedup. The first condition was unusually slow in both builds, including maxima of 164.55 and 161.93 ms with ground objects off at native resolution. Comparing a later warm setting to the first setting overstates the benefit of enabling detail. The stress row has 240 frames, 4 draws and 1,120,258 primitives on each build. It measures the inherited small-object instancer with 20,000 pieces in view.

| 900p uncapped | 4B.1 draws | 4C draws | 4B.1 primitives | 4C primitives | 4B.1 RSS MiB | 4C RSS MiB |
|---|---:|---:|---:|---:|---:|---:|
| Low | 169.4 | 174.3 | 291,061 | 292,533 | 413.7 | 427.4 |
| Medium | 173.2 | 178.1 | 357,233 | 359,676 | 413.9 | 427.5 |
| High | 188.1 | 192.5 | 570,089 | 577,777 | 414.7 | 428.2 |

RSS values average the five site-end process readings. The matched Medium increase was **13.55 MiB** against a 128 MiB objective. First visible mesh in the uncapped run took 617 ms on v4 and 587 ms on v5. Entry through the settling gate took 2.288 and 2.607 s. Under VSync those measurements were 610 and 673 ms to first mesh, 2.188 and 2.760 s to settled entry. These wall times exclude initial plan generation. On the traversal launch v5 planning took 2.552 s, chart drawing 107 ms, graph preparation 283 ms, first mesh 640 ms from production entry and settled entry 2.832 s.

The separate Cedar Cove regression at 1600 × 900 uncapped returned 298.82 FPS Forward+, 344.91 Mobile and 481.45 Compatibility. It has no voxel or geological workload.

## Full game presets and repeated visits

A separate uncapped 900p sweep applied the game quality selector at every stop, including environment, surface shader, small details and independent rock rendering. All three levels retain the same gameplay obstacles.

| Quality | FPS | P50 ms | P95 ms | P99 ms | Max ms | Mean draws | Mean primitives |
|---|---:|---:|---:|---:|---:|---:|---:|
| Low | 184.61 | 5.012 | 7.939 | 9.852 | 112.626 | 141.0 | 256,477 |
| Medium | 172.78 | 5.655 | 8.061 | 8.777 | 24.199 | 178.1 | 359,676 |
| High | 155.51 | 6.332 | 8.293 | 9.007 | 11.062 | 233.9 | 621,533 |

Medium here had the same average draw and primitive counts as the matched 195.26 FPS run, yet ran 11.5% slower. The workload switches full presets between captures and ran later in the session. Clocks and thermal state were not fixed. This variation limits conclusions from small differences between builds. Low also had a 112.6 ms outlier despite warmup.

A separate process entered and left 20 v5 islands, seeds 155–174. Exit RSS rose from 382.06 MiB to 453.15 MiB and averaged 451.63 MiB over the last five exits. The largest high-water reading was 484.81 MiB. Engine static memory at exit stayed between 133.52 and 140.27 MiB. The final extension counters reported no active blocks or tasks. Retained allocator and driver memory means a clean exit from a visit does not return RSS to its original value. This test establishes behavior over 20 entries only.

## Separating the layers

Two further v5 900p Medium passes ran in opposite order, applying each configuration at each of the five sites. Ground details stayed on. The first row hides boulders and disables the finish, while retaining v5 terrain and the cut-depth correction. The next row enables the geological material. The third draws independent rocks. The fourth restores the physics layer. Every case prepares the stream and shapes. The camera sweep has a stationary controller, so the fourth row cannot measure the cost of walking into a convex shape.

| Enabled features | Forward FPS | Forward P50 / P95 / P99 ms | Reverse FPS | Reverse P50 / P95 / P99 ms | Mean draws |
|---|---:|---|---:|---|---:|
| Revised field | 180.26 | 5.289 / 7.564 / 8.166 | 201.01 | 4.792 / 6.900 / 7.739 | 173.1 |
| Plus stone finish | 194.87 | 4.969 / 6.893 / 7.577 | 199.74 | 4.837 / 7.001 / 7.787 | 173.1 |
| Plus boulder drawing | 195.47 | 5.003 / 6.836 / 7.699 | 197.32 | 4.847 / 7.200 / 7.898 | 178.1 |
| Plus collision layer | 196.88 | 4.998 / 6.803 / 7.477 | 185.03 | 5.072 / 7.829 / 8.509 | 178.1 |

The slowest condition changed with order. The field-only row had a 48.74 ms maximum when first. The fully enabled row had a 45.11 ms maximum when first. Default boulder drawing added about five calls and 835 primitives per frame in these camera loops. Any independent FPS cost for the finish or enabling the physics layer is too small to identify reliably from these sweeps. The traversal and dense contact test time owner changes directly.

## Dense boulders and support checks

The supplemental two-process run used High for its final synthetic test. It injects a 20 × 20 grid of nominal 1.25 m claims on the 845305 meadow, reserves the player's clearance and uses production spacing, contact and hull tests. It yielded 377 resident rocks and 298 active owners on one body. The 240-frame uncapped 1600 × 900 rotation averaged 141.42 FPS with 5.542 / 15.301 / 17.375 / 19.370 ms P50 / P95 / P99 / maximum. The last counter sample showed 495 draws and 404,847 primitives. The controller was stationary. The extreme density is [illustrated here](rocks/verification.jpg).

The largest cell integration slice in this test was 25.05 ms, a real loading risk. Total placement across the read process was 529.87 ms. Twelve alternating 5 m viewer moves returned to 298 owners. Cumulative collision management rose from 41.51 to 47.29 ms and RSS changed from 413,872 to 413,876 KiB. This is 5.78 ms of owner updates in total, excluding solver cost. The fixture verified geometry cache release and zero used voxel blocks at exit. The first supplemental run failed a test assertion that sampled intermediate tunnel states. Its timing was discarded. The corrected run passed both processes. Its editor time was 18.382 ms, save 125.909 ms and restored entry 4.977 s.

## Run locally

Use the [standard setup](../README.md). Test worlds use disposable data homes. Run graphical commands sequentially. The old control uses the original checkout's `./tests/details.sh profile` with the same engine, pinned extension, power profile and display. The native sweep defaults to the Zenbook resolution. Use SIZE for a different panel and match both builds.

```sh
./test.sh
./test.sh --graphics
./production.sh test
./production.sh graphics
./islands.sh verify --headless
./islands.sh restart
./tests/character.sh
./tests/details.sh test --headless
./run.sh --headless -s tests/rock_forms.gd
./run.sh --headless -s tests/rock_probe.gd -- 845305 845310 158 845306 845643 845571
./run.sh --headless -s tests/rock_sites.gd -- 158 845305 845310
./tests/rock_survey.sh
./tests/rocks.sh --headless
ROCK_STRESS=1 ./tests/rocks.sh --disable-vsync
ROCKS=1 ./tests/details.sh profile
./tests/art.sh detail_layers 0 --disable-vsync
REVERSE_LAYERS=1 TAG=-reverse ./tests/art.sh detail_layers 0 --disable-vsync
./tests/art.sh detail_presets 0 --disable-vsync
ROCKS=1 ./tests/art.sh cycles 0 --disable-vsync
ROCKS=1 TAG=-current ./tests/details.sh traversal
./benchmark.sh
```

Local evidence for this session is under `benchmarks/c-baseline/`, `benchmarks/rocks/` and `benchmarks/art/`. The retained timing logs include `endurance.log`, `current-profile.log`, `matched-control.log`, `current-layers.log`, `reverse.log`, `presets.log`, `cycles.log`, `latest.log`, `final-supplement.log`, `probe.log` and `continuity.log`. Use `power-1800-current.csv` for the continuous traversal. Generated logs and the isolated baseline copy stay out of version control.
