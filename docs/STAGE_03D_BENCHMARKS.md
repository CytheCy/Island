# Stage 3D measurements

Fedora, Intel Core Ultra 7 155U and integrated Intel Graphics MTL, Mesa 26.3.2, Godot 4.8.stable.official.6b1d9928d standard Linux, pinned Voxel Tools. The visible island test uses Compatibility OpenGL 4.6, Medium, full render scale, 1600 × 900 X11 via XWayland and VSync unless stated otherwise. The Wayland check requested 840 × 470 logical and reported 1596 × 893. Temporary XDG data homes isolate player state. Only one visible game runs at a time.

Frame intervals come from monotonic process times. FPS is frame count over elapsed time, and frame percentiles are nearest rank. They include scheduling, presentation and integration. They do not measure isolated GPU time, actual panel refreshes or input latency. Linux VmRSS and VmHWM are in KiB. Incremental memory compares preplan process RSS with the largest sampled resident or high-water value. This includes trace storage, mappings, native pools and allocator retention. It cannot distinguish all graphics allocations on the shared-memory GPU.

## Reproduction

Use the [validation sequence](GEOGRAPHICAL_VALIDATION.md) and inspect completion markers as well as the process status. These additional routes were used for rendering and pacing.

```bash
./test.sh
./test.sh --graphics
./test-lab.sh
./test-lab.sh --graphics
./production.sh test
./production.sh graphics
./benchmark.sh
./islands.sh character-cost --disable-vsync
./tests/character_benchmark.sh
```

The final launcher wraps the 1,800-second route in a power logger. It writes `benchmarks/character/power.csv` and `benchmarks/character/sustained.log`. Each 15-second record includes time, AC online, battery status, platform profile, battery energy and instantaneous battery power where available. Battery charging power cannot establish package or wall power. Tests of the browser, water visibility, repeated loading and the original survey on December 24 were on a separate test session that started on battery. There is no continuous supply record for those tests.

## Preparation and retention

The initial 350-key survey ran in concurrent processes. Median plan and chart was 4.324 s. The matched first 100 median was 4.436 s. The survey was designed for coverage and also overlapped other checks. Use the sequential replay for comparison with Stage 3C.

The extended separate test instantiated 20 new plans and 20 restored scenes on seeds 155–174. It saved explicitly, reused the prepared plan for each restore and checked for empty queues and zero used voxel bytes on final exit. The median restore was 2.906 s, range 2.396–3.708 s. These are headless scene timings under mixed load. No graphics conclusions follow from them.

| After restore | 1 | 5 | 10 | 19 | 20 |
|---|---:|---:|---:|---:|---:|
| Resident MiB | 309.46 | 335.93 | 337.52 | 338.48 | 354.88 |
| Godot static MiB | 186.78 | 187.53 | 196.10 | 189.30 | 204.74 |

Preplan RSS was 187.55 MiB. The first rise flattened for much of the sample. The final, larger 6,834-quad plan raised both readings. Exit RSS was 323.01 MiB with zero outstanding jobs, zero used voxel bytes and 10.9 MiB pool capacity. Small retained allocations remain unresolved. Repeated loads can temporarily hold several plans through local references, work queues and bounded history. This test does not establish leak freedom over multi-hour sessions, all graphics resources or large edited databases.

## Water cost

XWayland, seed 155, 4,860 quads in 54 batches, 12.445 ms initial mesh preparation. A fixed view over water used VSync off. Warm for 60 frames after each change, then measure 800 intervals. Only water batch visibility changed. Bed displacement, dampness and ground shader work remained enabled.

| Visible | FPS | P50 ms | P95 ms | P99 ms |
|---|---:|---:|---:|---:|
| Yes | 239.70 | 4.076 | 4.706 | 4.855 |
| No | 270.26 | 3.527 | 4.315 | 6.517 |
| No | 273.43 | 3.536 | 4.191 | 5.809 |
| Yes | 237.93 | 4.116 | 4.687 | 4.854 |

The average of the two whole-frame means went from about 3.68 to 4.19 ms, a difference of 0.51 ms. The Stage 3C test used a different view on seed 158 and fewer water quads with a shorter visibility distance. These tests cannot isolate the cost of one shader or predict scrolling tails.

## Save and edit checks

The December 24 v4 seed 155 integration check saved a dig, a material stroke and a pose, then loaded an independently saved second geology and alternated restores through the catalog. Times include live collision settlement and, for restore, regeneration. The startup sample includes 14 additional physics ticks. Worker cancellation was measured from replacement request to observing the old worker released. It depends on the generation pass and process frame.

| Backend | Cancel ms | Startup s | Dig submission ms | Changed collision ms | Save ms | Regenerated restores s |
|---|---:|---:|---:|---:|---:|---|
| XWayland | 207.75 | 2.202 | 14.74 | 70.12 | 130 | 4.842 / 4.322 / 4.036 |
| Native Wayland | 182.92 | 3.476 | 8.01 | 40.30 | 126 | 4.083 / 6.371 / 4.612 |

The checkpoint path retains the quiet barrier, flush, database verification and manifest replacement. The recorded small saves cannot predict costs for much larger databases. The fixed-cove unsynced checks were 312.74 FPS Forward+, 365.40 Mobile and 519.52 Compatibility. One cached shader recompiled during the Cedar Cove smoke test. It passed. None of these numbers measure moving island terrain.

## Sustained traversal on December 26

The timed seed 158 run starts after preparing a v4 world and moving the player to the foot of the ascent. Plan generation was 2.402 s and chart drawing 103 ms. Scene integration took 399 ms, including a water mesh build of 17.567 ms for 7,948 quads in 100 tiles. The prepared load including settlement and 14 physics ticks took 3.185 s. Integration is part of loading. These operations precede the frame sample.

For the first 1,440 s the standard capsule walks, climbs and sprints under automatic heading control. The climb ends at 117.35 s. Ten moves sample creek, pond, wetland, outlet, seasonal bed, spring, bluff, valley, meadow and harbor. The move group covers loading and the two seconds after each move settles. The edit group covers the two seconds after requesting a dig. The other ground groups separate the ascent, ordinary walking and sprinting. The final 360 s move the camera and clipbox viewer over a looping 2,800 × 2,400 m path at 170–234 m elevation. The stored walker position is static during that phase. This is a developer flight with no capsule travel.

* Measured ground travel was 8,539.0 m after excluding displacements of 2 m or more per frame and ignoring loading. Some ground was crossed repeatedly. No measured 0.85 s window outside loading showed under 0.38 m of displacement. Zero jump requests. A fixed sampling window can miss shorter interruptions.
* There were 1,330 loading frames and 148 frames with wet feet. Of 229 physics observations off the floor, all were falling, supported by a ray and meshed. The largest observed gap was 0.771 m. There were 89 steep samples. No unmeshed or unsupported observations were reported.
* The dig at 684.011 s took 10.853 ms to submit. The local water update took 19 µs. The collision ray first reported the lower surface after 50.133 ms. This latency includes polling and physics. Checkpoint saving was timed separately to keep the traversal uninterrupted.

### Frame attribution

Each interval above 32 ms records phase, net changes in mesh count, data count and queued jobs, current task classes, static memory, native pool counters, draw calls, physics timing and the most recent local water rebuild duration. A ten-second trace includes total native allocations and deallocations. Queue and mesh counts are proxies for asynchronous completion and submission. These are end-of-frame samples. They can miss jobs entirely within one interval, and they do not expose individual Voxel Tools worker times, garbage collection, driver waits or presentation stalls.

Eight such intervals occurred in ordinary walk and sprint, one during relocation and none in ascent or edit. At 319.734 s the worst ground frame took 34.942 ms with five more meshes, 34 fewer jobs and 40 meshing tasks remaining. At 945.043 s the bluff relocation took 34.861 ms with 304 fewer meshes, 21,183 fewer data blocks and 16,207 additional jobs. Some walk outliers clustered around 1,196–1,217 s, including both net-zero activity and a frame with 714 new data blocks. The transition to flight at 1,440.041 s took 35.025 ms and shed 329 meshes and 18,145 data blocks while adding 20,146 jobs. A 38.058 ms flight frame at 1,571.857 s had no net queue change or pending jobs.

The earlier 185.38 ms interval lacks the corresponding event trace. It cannot be assigned to a relocation, integration or memory reclamation with confidence. The new trace shows a specific cost of changing the viewer abruptly and also shows long frames without a large request. The water value persists until the next rebuild and does not imply a new rebuild on every outlier.

### Frame results

The test ran uninterrupted for 1,800 seconds on December 26. The power log covers startup through shutdown from 08:29:47 to 08:59:56 PST. All 122 samples reported AC online, battery charging and Balanced. No package temperature, clock throttling or independent GPU utilization trace was recorded.

| Phase | Frames | FPS | P50 ms | P95 ms | P99 ms | Worst ms |
|---|---:|---:|---:|---:|---:|---:|
| Ordinary walking | 22,442 | 59.98 | 16.648 | 18.015 | 18.780 | 34.638 |
| Sprint | 54,156 | 59.99 | 16.645 | 18.012 | 18.729 | 34.942 |
| Mountain approach | 7,042 | 60.01 | 16.651 | 17.969 | 18.762 | 21.032 |
| Move and load | 2,630 | 60.01 | 16.667 | 17.782 | 18.754 | 34.861 |
| Dig and follow-up | 119 | 59.96 | 16.718 | 17.829 | 19.147 | 19.315 |
| All ground | 86,389 | 59.99 | 16.647 | 18.002 | 18.742 | 34.942 |
| Flight | 21,594 | 59.98 | 16.668 | 17.373 | 17.755 | 41.879 |
| Full v4 | 107,983 | 59.99 | 16.653 | 17.892 | 18.665 | 41.879 |
| [Full v3](STAGE_03C_BENCHMARKS.md) | — | 59.90 | 16.66 | 18.46 | 19.67 | 185.38 |

Six flight frames exceeded 32 ms. The longest frame at 1,717.659 s had unchanged counts, no pending work, 70 draw calls and a reported physics time of 0.084 ms. The 16.67 ms P95 target remains unmet on both the full route and the walking subset. The smaller maximum in this single run cannot establish that sporadic stalls are fixed. The v3 route used different terrain, had a sustained blockage on the ascent and did not have the same steering and edit workload.

### Streaming and memory

Preplan RSS was 256,576 KiB. The highest sampled RSS or HWM was 450,412 KiB, or 439.86 MiB. Incremental usage was **189.3 MiB** versus 181.8 MiB in Stage 3C and a limit of 1,024 MiB. Linux reported a slightly smaller HWM at shutdown, so the calculation uses the largest observation. This leaves considerable margin within the process metric. It gives no guarantee for future systems.

The frame-level maximum queue was 20,182 jobs. The 181 ten-second traces reached 452 meshes, 22,912 data blocks and 9.78 MiB in used voxel pool storage. The latter are sampled maxima. Teardown ended at 419.99 MiB RSS with no pending tasks, zero used voxel bytes and 57.34 MiB native pool capacity. Cumulative native standard allocation and deallocation were 520.1 and 508.9 MB. The remaining 11.3 MB and the process RSS include other runtime and allocator costs. Native voxel data had been returned to the pool. The operating system had yet to reclaim all resident pages.

## Sequential planning replay

Run `./tests/character_survey.sh timing` after the survey. The 100 keys 845301–845400 match the earlier comparison set. There was one headless CPU planner at a time after the graphics test. The system remained on AC and Balanced when checked during the replay. The 15 s power series covers the uninterrupted traversal only. Chart comparisons and file I/O run outside each measurement. Preview time excludes the browser, texture upload and optional layers. Three further seeds were used for examples and excluded from these timing statistics.

| Operation | Minimum ms | Median ms | Mean ms | Interpolated P95 ms | Maximum ms |
|---|---:|---:|---:|---:|---:|
| Plan | 1,533 | 1,938.5 | 2,142.7 | 3,312.5 | 3,471 |
| Draw chart | 99 | 107 | 107.6 | 113 | 134 |
| Combined | 1,635 | 2,049 | 2,250.3 | 3,421.2 | 3,579 |

The combined median increased by 441 ms from 1,608 ms. 54 previews exceeded two seconds compared with 24 previously. All 103 charts matched the corresponding PNG survey pixels. The replay also generated the [nine example recipes](ISLAND_DIVERSITY_SURVEY.md#reproduce-interesting-islands).

The largest mean cost was the coast including retries at 1,098 ms. Other mean timings were relief 174 ms, original weathering and access 88 ms, climate and cell preparation 48 ms, both drainage passes 180 ms, erosion 57 ms, basin tests 11 ms, streams 13 ms, moisture and soil 121 ms, water grid 120 ms and final checks, ascent and access 229 ms. The timings come from nested passes with millisecond resolution. Their sum can differ slightly from total time. Reuse of a matching coast and cancellation help with interaction. The longer cold preview and load remain regressions.

## Final integration replay

The December 26 UI test added a third world using a different water key. It also exercises exact frozen input values, gallery selection, valid and rejected imports and closing the menu mid-generation. The order of restores is original, alternate geology, alternate hydrology and original again. These single measurements differ from the startup on seed 158 and from the repeated prepared restores.

| Backend | Cancel ms | Load s | Dig ms | Collision ms | Save ms | Four restores s |
|---|---:|---:|---:|---:|---:|---|
| XWayland | 93.59 | 2.282 | 6.33 | 41.47 | 119 | 3.590 / 4.457 / 4.070 / 4.764 |
| Native Wayland | 33.18 | 2.972 | 7.22 | 43.61 | 123 | 3.577 / 4.064 / 3.807 / 3.828 |

These checks retained extra reference plans for comparisons. The XWayland baseline and exit HWM were 257,276 and 665,408 KiB, and native Wayland reported 300,636 and 774,108 KiB. Both exited with zero used voxel bytes and zero tasks. Cancellation is cooperative. The interrupted initial random seed and sampling point vary between runs. These latencies do not bound a worst-case cancellation.
