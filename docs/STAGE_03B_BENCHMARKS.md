# Stage 3B measurement record

Core Ultra 7 155U, integrated Intel Graphics MTL, Mesa 26.3.2, Godot 4.8 stable standard Linux x86-64, pinned Voxel Tools 1.7x. X11 via XWayland, Compatibility OpenGL 4.6, 1600 × 900, Medium, full scale and VSync enabled except where noted. Temporary XDG homes isolate settings and saves. Frame intervals use the process loop and monotonic time with nearest-rank percentiles. They include scheduling and presentation. These are engine frames. Each graphics test ran with one game window.

## Uninterrupted 30 minutes

The final run of `./islands.sh 1800` began at 14:39 Pacific on 2026-12-23. All 61 readings at 30-second intervals reported AC online, full battery and balanced profile. No competing tests ran. Seed 155 started at the first landing. After the load measurement it relocated to the low end of the planned approach before timing began. The first 24 minutes used the existing CharacterBody3D and normal movement actions. In each 120 s period it walked for 35 s and sprinted for 85 s. The player reached the summit at 164.77 s without jumping. Lookahead steering then explored downhill and near the coast, covering 8421 m including repeated loops, especially in the southwest. The last six minutes moved the camera and voxel viewer over a figure eight with ±1400 m X, ±1200 m Z and 170–234 m altitude. Compared with the [Stage 3A route](STAGE_03A_BENCHMARKS.md), elevation, ground trajectory and secondary LOD band differ.

| Segment | Frames | FPS | P50 ms | P95 | P99 | Worst |
|---|---:|---:|---:|---:|---:|---:|
| Ground | 86,355 | 59.969 | 16.651 | 18.328 | 19.370 | 42.476 |
| Elevated | 21,601 | 60.001 | 16.684 | 18.212 | 18.603 | 28.559 |
| Full | 107,956 | 59.975 | 16.664 | 18.289 | 19.252 | 42.476 |

The walker reported floor contact on 84,981 of 86,355 ground frames (98.41%). It did not report contact on 1374 frames. Ten-second samples remained above sea level and the route completed, but these samples cannot distinguish normal downhill airtime from momentary missing support. The prior route reported continuous contact. Instrument per-tick velocity, ground rays and mesh readiness before treating this as resolved.

| Metric | Stage 3A | Stage 3B |
|---|---:|---:|
| Average FPS | 60.00 | 59.98 |
| P50 ms | 16.693 | 16.664 |
| P95 ms | 18.654 | 18.289 |
| P99 ms | 19.515 | 19.252 |
| Peak incremental MiB | 111.4 | 132.7 |
| Matched 100 preview median s | 1.38 | 1.099 |
| Prepared load with settlement s | 1.020 | 1.738 |

The P95 remains above 16.67 ms. A single run does not establish a statistically significant pacing improvement. Seed 155 spent 751 ms planning and 60 ms drawing before launch. The larger LOD bands, refinement and more expensive graph add work during startup. A matched ablation of those costs remains open.

Preplan RSS was 246.1 MiB, initial RSS 317.9 MiB and observed peak 378.8 MiB, below the 1 GiB incremental ceiling. The 181 ten-second samples recorded 14,237–21,888 data blocks and 97–522 mesh blocks. Sixteen samples contained queued work. Per-frame peak summed jobs were 18,570 with a reported 0 MiB voxel pool in use at that instant. Generated placeholders and queued work are not fully represented by that pool. Teardown reported zero task counts and zero used voxel bytes, with 42.8 MiB allocated capacity. The larger peak and repeated loops warrant wider edited-world stress testing.

## Short traversal

Seed 155, 1024 m request, six clipbox levels, 300 intervals each. The first three phases begin at the harbor and move inland. The later named sites use settled relocations. Ridge steering follows the local downhill direction. These brief paths do not cover every type of descent.

| Phase | FPS | P50 ms | P95 | P99 | Displacement m |
|---|---:|---:|---:|---:|---:|
| Walk | 60.17 | 16.69 | 18.61 | 19.16 | 19.74 |
| Sprint | 59.99 | 16.62 | 18.88 | 19.71 | 33.93 |
| Reversals | 59.98 | 16.67 | 19.00 | 19.55 | 0.83 |
| Summit | 60.19 | 16.68 | 18.58 | 18.99 | 0 |
| Valley | 60.18 | 16.64 | 18.91 | 19.38 | 19.79 |
| Country sprint | 60.19 | 16.68 | 18.61 | 19.31 | 34.27 |
| Bluff | 60.19 | 16.69 | 19.12 | 19.70 | 19.57 |
| Ridge | 60.19 | 16.67 | 18.36 | 18.93 | 19.70 |

141 active nonzero transition masks agreed with recomputation. Six rapid moves plus return took 2581 ms with programmed waits. The 30 s control without VSync averaged 398.20 FPS, P50 2.49, P95 3.94, P99 5.10 and worst 18.30 ms. This route had considerable rendering headroom. The small difference between static summit and moving P95 with synchronization suggests that presentation contributes to the tail. No separate GPU timestamp or compositor trace is available. Preserve the sync setting. Compare presentation backends and isolate uploads before tightening the terrain budget.

## Editing and startup

Final XWayland verification measured 1881 ms from prepared plan to play including 14 extra physics ticks, 17.34 ms dig submission with history, 58.47 ms to a changed collision ray, 125 ms save and 2279–2453 ms for restores with regeneration. The native Wayland run before the clay-depth correction requested 840 × 470 and reported 1596 × 893. It measured 2136 ms, 10.47 ms, 43.79 ms, 120 ms and 2167–2261 ms respectively. These are single tests of small edits. Neither first changed pixel latency nor large-save costs were measured. Material/rock excavation and eviction are tested separately from this timing probe.

## Reproduction

Run from the repository root. For the offline survey use Python 3 with NumPy, SciPy, Pillow and DejaVu Sans. These are offline analysis dependencies only. The argument `old` runs the original generator in a separate pass. Keep the same seed interval for both.

```bash
mkdir -p benchmarks/geo
touch benchmarks/.gdignore
./run.sh --headless -s tests/island_plans.gd
./run.sh --headless -s tests/geology.gd
./run.sh --headless -s tests/geology.gd -- 845301 120 old > benchmarks/geo/old.log
./run.sh --headless -s tests/geology.gd -- 845301 120 > benchmarks/geo/new.log
python3 tests/geological_survey.py
./islands.sh verify --headless
./islands.sh restart
./islands.sh hike --headless --fixed-fps 60
./islands.sh verify --display-driver wayland --resolution 840x470
./islands.sh verify
./islands.sh travel
./islands.sh rocks
python3 tests/geological_gallery.py
./islands.sh 30 --disable-vsync
./islands.sh 1800
```

Inspect logs under benchmarks/ for assertion errors as well as the final PASS lines. To exercise the previous terrain in the original travel and duration routes, set ISLAND_LEGACY=1. For power logging read AC0/online and battery status under /sys/class/power_supply plus /sys/firmware/acpi/platform_profile. Peak process memory reads Linux VmHWM in KiB. Subtract preplan VmRSS, then divide by 1024 for incremental MiB. This includes the scene, planning, allocator retention, trace samples and some driver memory. Per-job bytes, collision-only allocations and full GPU residency are unavailable.

## Planning and native samples

An isolated sequential 120-key survey averaged 1219 ms to plan and draw. The median was 1071 ms, interpolated P95 1972 ms and maximum 2844 ms. Mean phase costs were 953 ms for the coast, validation and landing selection, 131 ms for layout and uplift, 75 ms for cover, ascent and view selection and 60 ms for chart drawing. These exclude UI upload, survey checks and file writes. The original 100 keys alone yielded 1099 ms median, 2134 ms P95 and six previews over 2 s. The Stage 3A publication reported 1380 ms, 3360 ms and 29 over 2 s under mixed load. The separate 20 keys had a median of 993 ms.

The retry count correlated with elapsed time at r = 0.81 over 120 keys. Version 2 uses horizontal flood runs in acceptance, skips the preliminary chart and reuses the accepted mask and landing set when only geology changes. Seed 155 regenerated from a cached coast in 515 ms. A competing-load survey with graphics and other headless tests had a 2047 ms median and 5243 ms P95. The improvements cannot be attributed entirely to the algorithm. Keep obsolete-job cancellation, test with background applications and profile rasterization before increasing preview resolution.

For seed 155, a slope and area scan on the same plan took 3.86 ms at 16 m, 14.70 ms at 8 m and 58.97 ms at 4 m. Respective areas were 4.998, 4.996 and 4.997 km². Land below 8° changed from 27.61% to 23.99% to 22.84%. The 4 m refinement pass itself cost 86.20 ms. These are resampling costs and sensitivity measurements. Full proposal generation runs only at 8 m. The finer image is built once on entry. The compact plan plus preview costs 6 MiB, up from 4.25 MiB. This excludes temporary data, dictionaries, paths, engine and graph copies.

A synchronous native generation microbenchmark over 256 route-aligned 16³ LOD0 calls yielded 1915 blocks/s. It excludes the mesher, collider and world integration. A separate probe of mixed geological columns detected 208 returns to solid above air and material IDs 1–8. Restart tests verified bedrock at −94 m. No per-worker throughput attribution or exhaustive undercut topology validation was available.
