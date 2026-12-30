# Stage 3C measurements

Fedora, Core Ultra 7 155U, integrated Intel Graphics MTL, Mesa 26.3.2, Compatibility OpenGL 4.6, Godot 4.8 stable standard, pinned Voxel Tools. The island launcher uses a fresh temporary data home, Medium, full render scale and VSync on unless overridden. X11 runs use XWayland at 1600 × 900. The Wayland check requests 840 × 470 logical and measured 1596 × 893. Visible tests run one at a time. Process frame times use monotonic microseconds and nearest-rank percentiles, including presentation and scheduling. They do not isolate GPU work or count distinct panel refreshes.

## Reproduction

From the repository root, use the installed extension, Godot and the existing offline Python environment with NumPy, SciPy, Pillow and DejaVu Sans. Set aside disk space for both sets of regional maps. Use the same keys for both generators. The measured paired comparison reused the stored 120 v2 binaries and PNGs and generated the next 20 with the same v2 code. The following recreates all of them.

```bash
mkdir -p benchmarks/hydro benchmarks/geo
touch benchmarks/.gdignore
./run.sh --headless --import
./run.sh --headless -s tests/geology.gd -- 845301 140 > benchmarks/hydro/matched.log
./run.sh --headless -s tests/hydro_survey.gd -- 845301 140 > benchmarks/hydro/survey.log
python3 tests/hydro_gallery.py
./run.sh --headless -s tests/island_plans.gd
./run.sh --headless -s tests/geology.gd
./run.sh --headless -s tests/hydrology.gd
./islands.sh restart
./islands.sh verify --headless
./islands.sh verify --display-driver wayland --resolution 840x470
./islands.sh verify
./islands.sh travel
./islands.sh banks
./islands.sh cost --disable-vsync
./islands.sh water
python3 tests/hydro_gallery.py gallery
./islands.sh support --headless --fixed-fps 60
./islands.sh water-hike --headless --fixed-fps 60
./test.sh
./test.sh --graphics
./test-lab.sh
./test-lab.sh --graphics
./production.sh test
./production.sh graphics
./benchmark.sh
./islands.sh 1800
```

Inspect logs for errors in addition to exit status. The two verify display runs overwrite the same default log. The support replay accelerates the v2 ground phase at a fixed timestep for physics diagnosis only. Use the last command for wall-clock measurements. Sample /sys/class/power_supply/AC0/online, BAT0/status and /sys/firmware/acpi/platform_profile at 30 s intervals. Read Linux VmRSS and VmHWM in KiB. Incremental memory subtracts preplan RSS from peak HWM. It includes engine, graph, driver mappings, trace data and allocator capacity. GPU residency and per-worker memory cannot be isolated from these readings.

## Planning

The [140-key survey](hydrology/survey.csv) ran sequentially. Plan and draw median 1.608 s, mean 1.708 s, interpolated P95 2.562 s, maximum 3.140 s. Thirty exceeded 2 s. The first 100 had a median of 1.608 s and 24 above 2 s versus 1.099 s and six in Stage 3B. The original 120 had a median of 1.587 s. Measurements exclude UI texture upload, additional survey checks and file writes.

| Phase | Mean ms |
|---|---:|
| Coast, retries and validation | 955.8 |
| Uplift | 133.4 |
| Cover and original access | 76.6 |
| Climate and cell preparation | 30.6 |
| Drainage, both passes | 162.0 |
| Erosion | 55.6 |
| Basin detection and retention | 10.7 |
| Stream selection | 7.5 |
| Distance, moisture and soil | 91.0 |
| Refined bed, surface and quad preparation | 106.4 |

The v3 phases add about 464 ms before chart work. Coast retries still dominate the tail. Godot static allocation deltas around each entire plan averaged 20.17 MiB, range 19.43–21.25 MiB. That includes the original geological payload, chart, object overhead and the current survey record. Against the v2 6 MiB packed payload, a roughly 14 MiB increase is indicative only. Inactive seed 158 compressed to 975,860 bytes of extra regional layers plus retained metadata. The runtime height image costs 16 MiB compared with 4 MiB in v2. The additional deposit and wetness images are 4 and 0.5 MiB. Native copies, generated meshes, transient byte arrays and driver allocation complicate the 64 MiB hydrology target. The planning figures alone cannot certify it.

## Interaction and rendering

Seed 155 verification used the prepared v3 first landing with 14 extra physics ticks. XWayland measured 2.173 s prepared load, 16.67 ms dig submission, 62.10 ms to changed collision, 139 ms save and 3.21–3.39 s for v3 restores. The alternating v2 restore took 2.64 s. Wayland measured 2.555 s load, 10.31 ms submission, 61.66 ms changed collision, 125 ms save and 3.49–3.55 s for v3 restores. These are small single checkpoints. Stage 3B XWayland reported 125 ms save and 2.28–2.45 s restore. The first v3 verification world added 98 bytes of raw mask for 778 quads plus Variant framing. An independently restarted excavation restored all 16 hidden quads.

For a sensitivity check, seed 158 showed the same above-pond view with VSync off. Its 2,532 quads in 58 tiles took 7.47 ms to prepare on the main thread. Each toggle warmed for 60 frames, then measured 800. The whole-frame mean cost across both runs increased from 3.92 to 4.08 ms with water visible, roughly 0.16 ms. This comparison includes timing drift. The ground shader and hydrological heightfield remained enabled.

| Visible | FPS | P50 ms | P95 | P99 |
|---|---:|---:|---:|---:|
| Yes | 246.87 | 3.513 | 6.330 | 6.728 |
| No | 256.52 | 3.591 | 5.241 | 5.571 |
| No | 254.34 | 3.682 | 5.129 | 5.383 |
| Yes | 243.42 | 3.846 | 5.329 | 6.583 |

## Short traversal and retention

Seed 155 checked 141 active nonzero transition masks. Six rapid moves and return took 2.566 s including programmed waits. Each other phase sampled 300 intervals. The 35.04 ms maximum walk frame and 40.81 ms sprint frame caution against using the static water comparison to predict tails.

| Phase | FPS | P50 ms | P95 | P99 |
|---|---:|---:|---:|---:|
| Walk | 59.14 | 16.683 | 18.344 | 33.020 |
| Sprint | 59.75 | 16.597 | 18.157 | 19.343 |
| Reversals | 59.97 | 16.639 | 17.927 | 18.744 |
| Summit | 60.18 | 16.648 | 17.520 | 17.880 |
| Valley | 60.20 | 16.633 | 17.741 | 18.552 |
| Country sprint | 60.18 | 16.631 | 18.000 | 18.781 |
| Bluff | 60.17 | 16.671 | 17.903 | 18.281 |
| Ridge | 60.17 | 16.684 | 17.422 | 17.687 |

The eight gallery load RSS samples were approximately 356, 404, 428, 424, 431, 426, 431 and 423 MiB. Teardown showed 391 MiB with zero tasks and zero voxel bytes in use, above the initial 252 MiB. This flattens after the third visit but cannot distinguish allocator retention, driver caching or a small leak. A repeated world switch can temporarily hold two plans. Inspect longer sessions with allocator tracing before assuming complete reclamation.

## Freshwater crossings

Seed 158, XWayland, VSync enabled. The route approached each site from the east and tested dig and undo locally. At the creek it also checked add, water suppression, undo and reappearance. Walking used ordinary controller inputs. Each phase ended at 240 frames or when deep water triggered recovery.

| Phase | Frames with wet feet | P50 ms | P95 | P99 |
|---|---:|---:|---:|---:|
| Creek | 122/240 | 16.543 | 18.444 | 18.784 |
| Seasonal bed | 0/240 | 16.550 | 18.290 | 19.344 |
| Wet ground | 0/240 | 16.578 | 18.348 | 18.763 |
| Cascade | 54/240 | 16.594 | 18.245 | 18.630 |
| Outlet | 118/240 | 16.608 | 18.398 | 19.143 |
| Pond | 132/187 | 16.539 | 18.480 | 19.149 |

The first shoreline test attempted undo while the walker overlapped the restoration box. The safety check rejected that operation. Moving the test start 3 m farther back allowed a full pass. Pond entry and a separate deep relocation both returned the walker to the first shore. The wet-ground site triggered no immersion, as expected for damp soil.

## Uninterrupted 30-minute traversal

On December 23, 2026, the graphical process launched at 15:51:58 Pacific and completed at 16:22:05 including preparation and shutdown. The full result, 181 traces and END marker are in the local file `benchmarks/hydro/sustain.log`. The separate power log contains 35 samples through 16:08:59. All recorded AC online, battery full, balanced profile. The last 13 minutes have no independent power telemetry. No other test ran concurrently.

The 1,800 s sample used seed 158 to exercise multiple freshwater types. Its preview took 1.280 s and entry took 2.045 s. The first 24 minutes included the mountain ascent attempt and ten planned moves between creeks, pond, wetland, outlet, seasonal bed, spring and meadow. Walking and sprinting covered approximately 7.34 km excluding relocations of 2 m or more per frame. The final six minutes moved the viewer and camera in a figure eight across ±1,400 m X and ±1,200 m Z. The route, seed and number of relocations differ from Stage 3B, so the deltas cannot be attributed to freshwater alone.

| Phase | Frames | FPS | P50 ms | P95 | P99 | Maximum |
|---|---:|---:|---:|---:|---:|---:|
| Ground including relocations | 86,305 | 59.934 | 16.654 | 18.602 | 19.701 | 185.378 |
| Elevated streaming | 21,520 | 59.773 | 16.673 | 17.701 | 18.870 | 76.009 |
| Full | 107,825 | 59.902 | 16.660 | 18.464 | 19.673 | 185.378 |

| Comparison | Stage 3B | Stage 3C |
|---|---:|---:|
| Average FPS | 59.98 | 59.90 |
| P50 ms | 16.66 | 16.66 |
| P95 ms | 18.29 | 18.46 |
| P99 ms | 19.25 | 19.67 |
| Incremental peak RSS MiB | 132.7 | 181.8 |
| Matched 100 median preview s | 1.10 | 1.61 |
| Prepared startup s | 1.74 | 2.05 |

Preplan RSS was 249.4 MiB. The highest trace was 431.2 MiB. The measured incremental increase over Stage 3B was 49.1 MiB. It stayed inside the 1 GiB ceiling. The change is consistent with the provisional 64 MiB hydrology goal, but it does not isolate that allocation. At five-minute intervals including time zero the RSS values in MiB were approximately 400, 411, 417, 419, 421, 431 and 431. Ten-second samples showed 103–447 mesh and 14,250–22,388 data blocks. Seventeen samples had queued work. Peak per-frame summed tasks reached 19,714. At shutdown all task counts and used voxel bytes were zero, with about 56.4 MiB retained pool capacity.

The ground phase included 1,140 loading frames and 1,111 wet-foot frames. Floor contact was reported on 84,892 of 85,165 nonloading process frames (99.68%). Physics polling counted 279 airborne ticks, all falling. Every ray hit support, none of the neighborhoods failed the meshing check and no probed ground was over 10 cm above the walker. Maximum vertical gap was 0.98 m and the longest airborne run was 31 ticks. These counters use different clocks.

**Ascent limitation.** The automated no-jump route remained stationary at (−463.699, 129.329, 251.967) from at least the 70 s through 270 s samples with zero queued jobs. The steering phase change resumed travel. The reported distribution includes that interval. A separate fixed-step test with the existing jump action on stalls reached all 39 waypoints on seed 158 with two jump requests. A regional ascent does not guarantee an uninterrupted walk.

The synced P95 missed 16.67 ms. The short unsynced water comparison shows substantial rendering headroom but cannot explain a 185 ms outlier. The trace does not timestamp individual outliers against uploads or relocations. Compare like-for-like paths and capture render, presentation and mesh integration timings before changing quality settings.

## Separate Cedar Cove controls

The unchanged fixed-cove camera circuit used 1600 × 900 Medium with VSync disabled. Forward+ reached 134.07 FPS with P50/P95/P99 of 6.60/14.23/16.89 ms. Mobile reached 153.08 FPS with 5.55/11.73/12.14 ms. Compatibility reached 490.04 FPS with 1.99/2.85/3.28 ms. These are short standalone checks, with different content and presentation behavior from the island trial.

## Stage 3B airborne investigation

Two fixed-step headless physics replays used Salish v2 seed 155 and 86,400 ground steps each. At each nonloading off-floor tick the harness checked velocity, a ray starting 0.5 m above the feet and extending 20 m below, slope against the 49° floor limit and the controller's meshing gate. The second run also armed a higher fallback ray. The adaptive steering and asynchronous streaming produce different trajectories. These are physics observations only.

| Replay | Air ticks | Steep hits | Ray misses | Unmeshed | Falling faster than 0.3 m/s | Longest run |
|---|---:|---:|---:|---:|---:|---:|
| Initial | 784 | 610 | 3 | 0 | 781 | 99 |
| Repeat | 468 | 400 | 0 | 0 | 468 | 124 |

Neither pass observed a successful ray with support more than 10 cm above the walker. Maximum measured gaps were 0.59 and 1.83 m. The repeat never needed the higher ray. Most airborne samples are consistent with descending or sliding over geometry the controller classifies as too steep to be a floor. Three initial misses remain unclassified. Mesh readiness is not proof of collision completeness, and the original Stage 3B run had no per-tick telemetry. No reproducible fall-through, streaming hole or physics timing defect justified changing floor detection. Capture local triangles, slide contacts and simultaneous offset rays if the misses recur.
