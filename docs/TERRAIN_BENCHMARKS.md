# Stage 2A measurements

For [Stage 2B results](STAGE_02B_BENCHMARKS.md), see the separate production notes. Both stages use the same pinned extension.

## Reproduction

Use the [verified toolchain](VOXEL_DEPENDENCIES.md) and one unobstructed visible window. The launcher preserves saved settings by bypassing them for these runs. Each process uses seed 155, the grove, 72° FOV and Medium shadows. The default is Compatibility, 1600 × 900, 100% scale. Commands accept distance in meters and sample duration in seconds.

```bash
./terrain.sh throughput 128 30
./terrain.sh pacing 128 30
./terrain.sh sustain 128
OCTREE=1 ./terrain.sh sustain 128
./terrain.sh throughput 64 15
./terrain.sh throughput 256 15
./terrain.sh fullscreen 128 15
./terrain.sh forward 128 15
STYLES=3 ./terrain.sh throughput 512 15
STYLES=3 ./terrain.sh throughput 1024 15
BARE=1 STYLES="2 3" ./terrain.sh throughput 128 30
```

Styles 1, 2 and 3 mean blocky, smooth and hybrid. BARE omits trees. OCTREE restores the older smooth streaming mode. Each command replaces the corresponding benchmarks/lab-MODE-DISTANCE-STYLE.log. Archive logs before repeating a configuration. Gallery runs are separate.

## Method

On 2026-12-22 the test machine was the Fedora 44 KDE Plasma Wayland laptop, Core Ultra 7 155U, Intel MTL integrated graphics, Mesa 26.3.2, about 30 GiB system RAM, balanced, discharging. Godot 4.8 stable used X11 through XWayland for benchmarks. VSync off measures throughput. VSync on measures process pacing including presentation waits. A rendered engine frame need not be displayed separately. No headless FPS or GPU claims.

The camera follows a 30-second aerial ellipse with 80 m and 42 m radii at 27–57 m altitude, looking toward the inlet. The viewer follows it, including vertical motion. Peak horizontal speed is about 17 m/s. A 10-second moving warm-up precedes samples. Fifteen seconds covers the first half of this route. The five-minute tests cover ten circuits. They exercise rapid streaming and elevated viewing, without simulated walking, collision checks along the route or repeated brush strokes. Use the integration tests for those checks. The route is shared across styles, with different triangulation, culling and visible bounds.

FPS is frame count over summed monotonic process intervals. Millisecond percentiles use nearest rank. Draws and primitives are arithmetic means of Godot frame counters. Max includes OS, driver and streaming delays. A long frame cannot be attributed to meshing from this trace alone. A foreground window can miss timing targets on a busy machine. Some headless checks and dependency setup overlapped the long runs. Use idle-machine repeats on battery and AC for hardware decisions. Package temperatures sample Linux x86_pkg_temp at 10 s intervals. No fan, GPU temperature or clock telemetry was collected.

Memory is process VmHWM from /proc/self/status. The delta subtracts RSS immediately before launch with Cedar Cove initialized and retained. It includes driver, allocator, scene and other overhead, and omits unreported GPU allocations. It is an estimate of incremental resident cost. F3 shows only native voxel pool bytes in use. A zero there can coexist with substantial live geometry because on-demand SDF samples can be discarded. Movement time runs from lab node creation to spawn ray contact and enabling physics. A first empty job queue can be temporary. Neither timing guarantees that every visible mesh has loaded.

## Five-minute exploration at 128 m

Each row contains 18,001 samples with VSync. The smooth and hybrid tests here used the original legacy octree. Use OCTREE=1 to reproduce. The separate teleport stress test later led to clipboxes as the interactive default. The five-minute measurements do not establish long-run clipbox behavior.

| Style | FPS | p50 ms | p95 | p99 | Max | Draws | Primitives | Movable ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Blocky | 60.00 | 16.68 | 18.34 | 18.84 | 21.60 | 272 | 754,211 | 737 |
| Smooth | 60.00 | 16.68 | 18.69 | 19.11 | 25.84 | 93 | 376,578 | 889 |
| Hybrid | 60.00 | 16.68 | 18.60 | 19.03 | 25.95 | 93 | 207,945 | 728 |

| Style | Peak process MiB | Estimated incremental MiB | RSS change from second 60 to 310 MiB | Package °C |
|---|---:|---:|---:|---:|
| Blocky | 803.4 | 565.2 | +0.5 | 47–56 |
| Smooth | 356.5 | 121.0 | +2.8 | 50–60 |
| Hybrid | 317.6 | 82.6 | +3.5 | 51–62 |

All met average FPS, P99 and estimated incremental RSS targets. All missed 16.67 ms at P95, similar to the original synced cove. No sampled interval exceeded 33.33 ms. This does not rule out streaming failures during abrupt reversals. Small late RSS increases require longer soak tests before concluding that memory is stable. No thermal throttling conclusion follows from temperature alone. The first blocky temperature reader emitted a stray UTF-8 diagnostic while reading sysfs. The table uses the numeric first line only and subsequent runs read just that line.

## Editing and generation probes

The graphical lab suite used 64 m and no trees. Times below are milliseconds. Each collision result is a single end-to-end observation from calling the brush to a changed physics ray at a 1.75 m radius. Simulation polling adds up to a physics tick or more when stalled. There is no GPU readback of the edited mesh. These early edits can overlap the surrounding area's initial load.

| Backend | Style | Remove CPU | Add CPU | Removal collision | Addition collision |
|---|---|---:|---:|---:|---:|
| XWayland | Blocky | 0.20 | 0.09 | 47.36 | 30.66 |
| XWayland | Smooth | 8.69 | 1.73 | 62.63 | 35.11 |
| XWayland | Hybrid | 10.33 | 1.68 | 46.05 | 33.90 |
| Wayland | Blocky | 0.12 | 0.08 | **696.28** | 33.34 |
| Wayland | Smooth | 11.00 | 2.00 | 69.22 | 27.19 |
| Wayland | Hybrid | 11.49 | 1.86 | 46.16 | 31.41 |

Only the native Wayland block removal exceeded 100 ms. Investigate loading pressure and presentation before attributing it to a specific backend. A single pair cannot establish typical latency.

The following synchronous XWayland microbenchmark builds the same 32³ LOD0 origin chunk plus the mesher's padding. Times average 20 calls after one warm-up. Shape creation includes extracting triangles from the mesh. This measures individual calls on the main thread and is separate from live background timings. F3 marks the latter unavailable.

| Style | Generator ms | Build mesh ms | Create trimesh shape ms |
|---|---:|---:|---:|
| Blocky | 4.49 | 1.43 | 6.79 |
| Smooth | 5.43 | 1.15 | 7.04 |
| Hybrid | 6.72 | 3.04 | 2.93 |

The hybrid simplification pass costs extra mesh time here and makes a smaller collision workload. Both SDF styles use identical generation code. Their timing difference reflects run variability. The suite checks occupancy and both collisions again after a viewer jump and a disk replay.

## Short runs on the interactive streaming configuration

Blocky uses fixed detail. Smooth and hybrid use clipboxes. Throughput means windowed Compatibility with sync off. Forward means Forward+ Vulkan with sync off. Fullscreen used Compatibility, sync on, 2880 × 1800 panel at 50% scale with 1440 × 900 reported 3D resolution. Windowed 128 m Compatibility covered a full 30 seconds. All other rows sampled 15 seconds. Compare styles within a group. The shorter half circuit looks at a different mixture of terrain than a full loop.

Peak and Δ are process high water and estimated increase in MiB, rounded. Ready/quiet gives time to movable spawn and first observed empty queue in ms from creation. Slow counts intervals over 33.33 and over 100 ms respectively. Warm-up intervals are excluded from frame statistics.

| Mode and m | Style | FPS | p50 ms | p95 | p99 | Max | Draws | Primitives | Peak | Δ | Ready / quiet | Slow |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| throughput 128 | Blocky | 223.44 | 4.28 | 5.36 | 13.61 | 19.48 | 268 | 745430 | 763 | 530 | 519 / 1693 | 0 / 0 |
| throughput 128 | Smooth | 510.80 | 1.93 | 2.40 | 3.34 | 19.91 | 78 | 336153 | 328 | 94 | 684 / 685 | 0 / 0 |
| throughput 128 | Hybrid | 627.29 | 1.57 | 1.95 | 2.60 | 8.49 | 79 | 196198 | 305 | 72 | 629 / 629 | 0 / 0 |
| throughput 64 | Blocky | 426.82 | 2.18 | 2.64 | 10.05 | 17.29 | 108 | 389406 | 442 | 209 | 493 / 884 | 0 / 0 |
| throughput 64 | Smooth | 478.50 | 2.01 | 2.41 | 3.41 | 16.84 | 94 | 379743 | 319 | 91 | 713 / 714 | 0 / 0 |
| throughput 64 | Hybrid | 597.28 | 1.63 | 1.98 | 2.63 | 7.95 | 94 | 207595 | 304 | 70 | 616 / 617 | 0 / 0 |
| throughput 256 | Blocky | 77.36 | 12.21 | 18.57 | 22.57 | 25.14 | 839 | 1986176 | 2086 | 1852 | 1639 / 10103 | 0 / 0 |
| throughput 256 | Smooth | 442.31 | 2.18 | 2.60 | 3.52 | 17.64 | 106 | 409637 | 332 | 98 | 732 / 733 | 0 / 0 |
| throughput 256 | Hybrid | 570.09 | 1.70 | 2.09 | 2.87 | 9.85 | 106 | 220878 | 297 | 64 | 671 / 672 | 0 / 0 |
| fullscreen 128 | Blocky | 60.00 | 16.66 | 17.23 | 17.68 | 19.30 | 294 | 804875 | 908 | 673 | 886 / 3314 | 0 / 0 |
| fullscreen 128 | Smooth | 59.99 | 16.67 | 17.06 | 17.31 | 24.59 | 91 | 370756 | 338 | 103 | 984 / 985 | 0 / 0 |
| fullscreen 128 | Hybrid | 59.99 | 16.66 | 17.20 | 17.41 | 19.10 | 91 | 204433 | 310 | 73 | 738 / 739 | 0 / 0 |
| forward 128 | Blocky | 60.00 | 16.66 | 17.25 | 18.06 | 27.97 | 308 | 840104 | 1052 | 666 | 3021 / 4291 | 0 / 0 |
| forward 128 | Smooth | 60.00 | 16.67 | 17.13 | 17.53 | 18.48 | 94 | 379265 | 386 | 74 | 558 / 559 | 0 / 0 |
| forward 128 | Hybrid | 118.09 | 8.54 | 10.82 | 16.50 | 17.68 | 94 | 207234 | 368 | 56 | 368 / 751 | 0 / 0 |
| throughput 512 | Hybrid | 547.76 | 1.76 | 2.18 | 3.13 | 9.63 | 112 | 227666 | 303 | 69 | 844 / 844 | 0 / 0 |
| throughput 1024 | Hybrid | 514.42 | 1.91 | 2.34 | 3.17 | 13.88 | 116 | 230685 | 306 | 72 | 873 / 874 | 0 / 0 |

## Interpretation

* At 256 m the block viewer had 46,116 data blocks at the 10 s trace, compared with 6,900 in each SDF run. The block test exceeded 1 GiB incremental memory and missed P95. Keep the full-resolution window small if pursuing that look. Consider a separate collision viewer and coarse horizon.
* At the same instant the 64 and 128 m clipbox runs both had 6,444 data blocks. The minimum bands imposed by the LOD configuration can outweigh a smaller request. Test fewer levels or different bands to tune a true low preset.
* Hybrid at 512 and 1,024 m requested five and six levels with 8 and 16 m coarsest spacing. The 10 s traces show 9,644 and 12,388 data blocks. These short synthetic trials indicate feasible residency for a distant silhouette. The camera far plane was increased for the largest request. Fog obscures distant surfaces and the ocean has a finite extent. The runs do not establish kilometer-scale sightline quality, dense forest cost, distant edit fidelity or whole-island performance.
* Forward+ ran all three prototypes. The two 60 FPS rows despite disabled sync suggest presentation or driver pacing. No isolated GPU timing is available. There was no demonstrated reason to give up Compatibility's measured headroom. Fullscreen at half scale is a useful laptop option, with P95 still a little above 16.67 ms.
* The long octree route and current clipbox results cannot be compared as a controlled A/B test because duration and sync differ. Repeat both streamers with identical flags to investigate the streaming algorithm itself. Each script reports jobs and resident block counts. The queue is a snapshot and does not reveal the scheduler's full priority order.
