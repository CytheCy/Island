# Stage 4A measurements

Intel Core Ultra 7 155U, integrated Intel Graphics MTL, Mesa 26.3.2, Godot 4.8.stable.official.6b1d9928d standard Linux, Voxel Tools 1.7x. Visible Compatibility OpenGL 4.6 windows on XWayland, 1600 × 900 at full scale, Medium, 72° FOV, Salish v4 automatic seed 158 and 1,024 m request. The quality setting inside the Art Style Lab was 2 except in the feature test. The default desktop is a 2880 × 1800 60 Hz panel. Native Wayland at 840 × 470 logical produced 1596 × 893. That was a functional check.

FPS uses engine intervals divided by elapsed monotonic time. Nearest-rank frame percentiles in milliseconds include CPU, scheduling and presentation. GPU-only time and displayed frame rate are not measured. The camera replay and live capsule runs answer different questions. All terrain timings include the retained Cedar Cove scene. No engine headless frame rate is used.

## Five-minute traversal per treatment

December 26, Balanced, AC online and charging throughout all 104 readings in `benchmarks/art/power-300.csv`. Logs are `benchmarks/art/300-0.log` through `300-4.log`. Each fresh process runs 240 seconds of automatic heading, walking, sprinting, close looks and climbing, with a dig at about 114 seconds. The route moves to ten designated sites from 135 seconds, including creek, lake, wetland, bluff, valley and harbor. The last 60 seconds fly a common LOD route. Live steering reacts to collisions. The routes covered 1,349–1,367 m on foot and differed by a few metres. The paired test below instead repeats identical camera samples.

| Style | Frames | FPS | P50 | P95 | P99 | Worst | Incremental MiB | Prepared s | Dig CPU ms | Changed collision ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Original | 18001 | 60.00 | 16.655 | 17.759 | 18.420 | 29.405 | 212.2 | 1.990 | 13.55 | 48.23 |
| Natural | 17998 | 59.99 | 16.655 | 17.956 | 18.934 | 35.456 | 241.8 | 2.268 | 9.90 | 48.52 |
| Storybook | 18002 | 60.00 | 16.643 | 17.864 | 18.638 | 28.849 | 155.1 | 1.856 | 6.63 | 48.05 |
| Voxel | 18001 | 60.00 | 16.649 | 17.750 | 18.445 | 24.588 | 164.9 | 1.900 | 10.26 | 49.08 |
| Painterly | 18001 | 60.00 | 16.646 | 18.042 | 19.013 | 38.688 | 160.0 | 1.905 | 10.07 | 49.07 |

No style met the 16.67 ms P95 target. All five finished with zero pending jobs and zero used native voxel bytes. The only intervals above 32 ms were a 35.456 ms wetland relocation in Natural and the abrupt move into flight in Natural and Painterly (32.400 and 38.688 ms). Each coincided with roughly 19–20 thousand new jobs. The phase log separates moves and the two seconds after settlement, the dig and its follow-up, ascent, walk, sprint and flight. A dig is a single observation per run. Latency to the ray change includes polling and physics.

Incremental memory is the largest observed RSS or high water minus preplan RSS. Linux KiB values include allocator and driver retention, held graphs, native capacity and frame arrays. Variations in voxel pool capacity alone are large. These readings cannot rank shader memory. Do not add Godot's texture monitor to process RSS. These five runs predate the final breakup of ocean glints and reuse of the 4 m preparation grid. The final paired tests and extended run use both refinements.

## Paired camera replay

December 28, Balanced on battery. Each pass holds streaming fixed at Close, Shore, Creek, Summit and Cliff. Warm 50 frames per style, then sample 240 positions at each location, rotating and translating with the same angle sequence. There are 1,200 measured intervals per style and sync state. The first uncapped attempt resized during Summit. It is excluded. The repeat fixed the window size and checked every measured resolution. See `benchmarks/art/pacing-0-{on,off}.log`. Capture and encoding are separate.

| Style | Sync FPS | P50 | P95 | P99 | Worst | Uncapped FPS | P50 | P95 | P99 | Worst |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Original | 59.75 | 16.633 | 17.553 | 17.829 | 111.778 | 279.93 | 3.418 | 4.860 | 5.912 | 102.742 |
| Natural | 60.01 | 16.619 | 17.522 | 17.943 | 19.419 | 288.71 | 3.323 | 4.968 | 5.847 | 6.491 |
| Storybook | 59.99 | 16.617 | 17.496 | 17.819 | 18.300 | 277.59 | 3.526 | 5.032 | 5.875 | 7.054 |
| Voxel | 60.00 | 16.626 | 17.473 | 17.881 | 18.712 | 268.89 | 3.586 | 5.193 | 6.191 | 6.656 |
| Painterly | 60.01 | 16.629 | 17.515 | 17.871 | 18.746 | 272.70 | 3.564 | 5.027 | 6.096 | 7.446 |

Detailed Voxel had the highest uncapped mean interval of the four new styles and was chosen for endurance. This small difference is sensitive to order, thermal state and the camera mix. The repeatable long original Shore interval also penalizes the baseline mean. The paired uncapped P95 range of 4.86–5.19 ms suggests spare throughput on settled terrain. It does not reserve capacity for vegetation, shadow passes, complex buildings or integration spikes.

| Camera | Mean draws | Mean primitives |
|---|---:|---:|
| Close | 92.16 | 213,862 |
| Shore | 143.23 | 261,994 |
| Creek | 188.52 | 311,122 |
| Summit | 167.53 | 322,010 |
| Cliff | 170.21 | 306,906 |

All five columns matched these counters within each camera. Texture memory reported 21,065,086–21,065,374 bytes, about 20.09 MiB. The comparison harness keeps both material resources available. The high-water delta is not an isolated texture cost.

## Detail sensitivity and warm-up

At Close with sync off, Painterly quality levels 0, 1 and 2 produced 332.2, 310.9 and 305.0 FPS. That is about 0.27 ms mean difference from 0 to 2. Setting regional variation, local variation, surface detail, faceting or grass variation alone to zero at quality 2 gave 301.6, 302.3, 315.1, 299.9 and 299.4 FPS. Setting amplitudes to zero can still execute shader work. Quality is the intended cost control. In Detailed Voxel, base scales of 6.25, 12.5, 25 and 50 cm gave 291.8, 304.6, 294.1 and 298.1 FPS. Each scale also controls related larger and smaller accents. The short fixed-order samples do not establish a speed ranking. See `benchmarks/art/features-0.log` and `feature-00.png` through `feature-11.png`.

105 successive switches at Shore included five warm-up changes. Median / P95 / P99 / worst submission time over the next hundred was 0.335 / 12.942 / 13.660 / 13.754 ms. To frame_post_draw it was 16.308 / 20.333 / 21.775 / 22.740 ms. Returning to or leaving the original replaces per-block materials. Other switches update shared parameters. These figures exclude UI and preference file I/O. The first switch took 207.950 ms through drawing. With isolated empty Mesa and Godot caches it took **1,216.624 ms**, including 11.392 ms of submission. That is a user-visible first-use delay including compilation, driver work, sky and presentation. No separate driver compile timer was exposed. Loading the requested treatment at entry overlaps first use with streaming. Warm-up frames are excluded only from steady-state samples.

The switch process rose from 392,316 KiB resident to 405,628 after the first switch and 405,632 after change 105. The engine's texture reading remained constant after warm-up. See `switch-0.log` and `switch-0-cold.log` in the same directory. A plateau over 105 changes cannot exclude slow leaks.

## Twenty entries and exits

The graphical runner created 20 new v4 plans for seeds 155–174, cycled all five styles and dropped the scene after each visit. Each visit tested live support and dry feet. It checked release of the presentation object, native queue drainage and zero used voxel bytes. RSS before the first plan was 258.86 MiB. The largest sampled HWM was 471.82 MiB. Post-exit RSS after visits 1, 5, 10, 15 and 20 was 353.97, 435.37, 434.27, 432.87 and 437.97 MiB. The last static reading was 177.31 MiB. Allocator and pool capacity remain resident. See `benchmarks/art/cycles-0.log`.

Median compacted-plan expansion including decompression **and water grid reconstruction** was 113.1 ms. Median scene integration was 282.9 ms including graph creation 248.9 ms, map preparation 19.6 ms and baseline material creation 0.14 ms. Developer panel and style setup added a median 13.8 ms. The first observed mesh block arrived at 457.2 ms from entry. A settled player plus 14 physics ticks took 2.095 s. A block count can precede the first complete view. The active plan now reuses the exact grid computed in water preparation once, then releases that reference. Seed 158 compared identical height bytes, taking 209.1 versus 297.1 ms for the 2 m grid on XWayland and 201.7 versus 287.3 ms on Wayland. This changes no samples. Only one active grid is retained until consumption or compaction.

The [Stage 3D reference](STAGE_03D_BENCHMARKS.md) reported a prepared 3.185 s on 158 and a 2.049 s median preview. The launch marker, spawn recovery, earlier landing, supply and sampling differ. The shorter observed startup cannot be attributed solely to the cache. No acceptance rule, chart or generator version changed.

## Sequential preview replay

On December 28 after all graphical runs, one headless CPU planner processed automatic keys 845301–845400 in order. Power checks during the replay and at completion showed Balanced on battery. Stage 3D used AC. The 100 decoded charts matched the archived survey pixels. All nine example recipe files retained their checksums, including the six rewritten by this replay. Timing covers plan creation and chart drawing. The browser, texture upload, chart comparison and file I/O are outside the interval. See `benchmarks/art/sequential.log`. This isolated run supersedes the earlier timing pass that overlapped development.

| Operation | Minimum ms | Median ms | Mean ms | Interpolated P95 ms | Maximum ms |
|---|---:|---:|---:|---:|---:|
| Plan | 1,478 | 2,155.5 | 2,290.5 | 3,570 | 4,068 |
| Draw chart | 98 | 105 | 113.7 | 204 | 208 |
| Combined | 1,578 | 2,257.5 | 2,404.2 | 3,767.5 | 4,172 |

The median was **208.5 ms slower** than Stage 3D. 69 previews exceeded two seconds compared with 54 previously. The lab does not run during this test. The results show no cold preview improvement, and differing power conditions prevent isolating a code regression.

Coastline planning including retries averaged 1,177.5 ms against the previous 1,098 ms. It consumed 3,038 ms of the slowest 4,172 ms preview on 845371. Final access, ascent and checks averaged 248.7 ms against 229 ms. Other means in milliseconds were relief 180.4, early weathering and access 92.7, climate and cell preparation 50.7, drainage 190.4, erosion 61.7, basin tests 12.5, streams 13.9, moisture and soil 129.3 and water grid 129.7. Timings use millisecond counters, so individual phases need not sum exactly. The priority for further investigation is redundant work inside coastal attempts. Changing acceptance thresholds or skipping retries would risk changing deterministic islands. The launch grid reuse measured above applies after preview generation.

## Uninterrupted Detailed Voxel run

December 28, 09:27:09–09:57:18 PST including setup and shutdown. All 122 telemetry samples reported battery discharging, AC offline and Balanced. See `benchmarks/art/power-1800.csv` and `benchmarks/art/1800-3.log`. This is a 1,800-second real-time VSync run. The 25-minute five-style series above had AC power. The different supply, spawn corrections, starting landing and scripted pitch changes limit direct comparison with Stage 3D.

Over the full 1,809 seconds, reported battery energy fell from 43.229 to 37.202 Wh. The 6.027 Wh difference implies about 12.0 W for the whole laptop. The median sampled discharge rate was 11.36 W. The earlier five-minute runs reported charging, so those battery readings cannot establish total system consumption on AC.

| Phase | Intervals | FPS | P50 | P95 | P99 | Worst ms |
|---|---:|---:|---:|---:|---:|---:|
| Walk | 22430 | 60.00 | 16.652 | 17.935 | 18.628 | 33.532 |
| Sprint | 54541 | 60.00 | 16.657 | 17.956 | 18.665 | 28.110 |
| Ascent | 7073 | 60.01 | 16.662 | 17.830 | 18.452 | 22.204 |
| Developer move and loading | 2208 | 59.26 | 16.666 | 17.946 | 19.801 | 202.832 |
| Dig and follow-up | 118 | 59.02 | 16.720 | 18.304 | 23.928 | 40.073 |
| All ground | 86370 | 59.98 | 16.656 | 17.940 | 18.649 | 202.832 |
| Flight | 21598 | 59.99 | 16.649 | 17.489 | 17.861 | 75.832 |
| Overall | 107968 | 59.98 | 16.654 | 17.861 | 18.563 | 202.832 |

Plan and chart took 2,592 and 102 ms. Scene integration took 328.3 ms including 254.4 ms of graph preparation and 19.1 ms of water mesh creation. Direct art setup took 5.58 ms. Prepared entry through settlement and 14 ticks was 2.090 s. These times precede frame sampling. Process RSS started at 261,340 KiB, peaked at 436,048 KiB and exited at 419,680 KiB. The increase was **170.6 MiB**. Tasks and used voxel storage drained at shutdown. No independent GPU, package power or thermal instrumentation was available.

The walker climbed in 117.87 s, covered 8,614.5 m excluding large displacements, recorded 236 wet frames and requested no jumps. Physics probes saw no missing support or unmeshed ground. The largest sampled floor gap on a falling frame was 1.19 m. The edit at 684 s took 27.46 ms to submit and the changed ray appeared after 81.60 ms.

Fourteen frames exceeded 32 ms. Eleven were relocations, one was the edit, one was a walk frame with zero net mesh, data or job change, and one was the transition to flight. The 202.832 ms outlier at 725.22 s coincided with moving to the seasonal channel, losing 345 meshes and 18,400 data blocks and queuing 20,790 jobs. The 75.832 ms flight entry dropped 275 meshes and added 19,846 jobs. These are end-of-frame associations. The measurements do not isolate a single scheduler, CPU or GPU cause. Compared with Stage 3D's 41.88 ms worst interval, this is a serious tail latency problem.

### Repeatable Shore investigation

Both fixed-camera tests had a long frame on Original Shore. A further uncapped Close → Shore → Shore → Close → Shore run reproduced it at frame 142 on the first Shore sweep, 96.596 ms, zero pending jobs and 142 draws. The second and third original Shore sweeps peaked at 4.540 and 4.889 ms. No other sweep exceeded 20 ms. The exposed pipeline counts were zero. First-use work is plausible but driver compilation is unconfirmed. See `benchmarks/art/stalls-0.log`.

## Cedar Cove regression

The separate `./benchmark.sh` run on December 28 completed all three 1600 × 900 XWayland passes with VSync off and 272,528 primitives at the start. Each sampled 15 seconds after 5 seconds of warm-up. Forward+ recorded 305.06 FPS and 4.45 ms P95, Mobile 356.80 FPS and 4.02 ms P95, and Compatibility 509.14 FPS and 2.87 ms P95. This small scene uses a different workload from Salish. The log is `benchmarks/art/graphical.log`.

## Reproduction

Run one graphical process at a time. The launchers use disposable user data. The gallery procedure is [separate](VISUAL_COMPARISON.md).

```bash
./tests/art_benchmark.sh 300 0 1 2 3 4
./tests/art.sh switch 0
./tests/art.sh cycles 0
./tests/art_profile.sh
./tests/art.sh stalls 0 --disable-vsync
./tests/art_benchmark.sh 1800 3
./run.sh --headless -s tests/character_survey.gd -- 845301 100 timing
```
