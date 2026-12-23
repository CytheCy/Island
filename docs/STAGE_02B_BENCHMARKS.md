# Stage 2B measurements

2026-12-23, Fedora KDE Plasma Wayland laptop, Core Ultra 7 155U, Mesa Intel Graphics MTL 26.3.2, battery discharging, balanced, Godot 4.8 stable, Voxel Tools 1.7x extension. Compatibility OpenGL 4.6, Medium, seed 155, 72° FOV, 1600 × 900 at 100% via XWayland except where marked. One visible Godot window at a time. Separate automated runs use temporary data homes and ignore saved settings.

## Reproduce

```bash
./production.sh test
./production.sh graphics
for distance in 64 128 256 512 1024 2048; do ./production.sh throughput "$distance"; done
./production.sh throughput 256 16
./production.sh tight 256
./production.sh pacing 256
./production.sh wayland 256
./production.sh fullscreen 256
./production.sh pacing 256 32 1800
```

The short camera/viewer route circles an 80 m radius at 34–70 m altitude with changing yaw. Five seconds warm up before 15 seconds of samples. Throughput and tight disable VSync. Tight changes the LOD0 distance from 64 to 48 samples. Other rows enable sync. Native Wayland requests 840 × 470 logical and reported 1596 × 893 effective pixels. Fullscreen is XWayland, 2880 × 1800 at 50% for 1440 × 900 3D. The long run uses an aerial figure eight across ±1650 m X and ±1280 m Z. Distance sums 3D camera displacement. Neither route simulates walking.

FPS uses engine frame counts over elapsed monotonic time. Percentiles use nearest rank process intervals in ms including presentation waits. These are not isolated GPU times or displayed image counts. Draws are frame means. Load is time after scene setup to a spawn floor ray and observed quiet queue. Data counts are at load, jobs are peak summed task counters during sampling. Peak is process VmHWM, Δ subtracts prelaunch RSS in MiB. Inspect logs under benchmarks/. Each configuration overwrites its log.

| Mode-request m-mesh edge | FPS | p50 | p95 | p99 | Max | Draws | Load ms | Data | Jobs | Peak | Δ |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| throughput-64-32 | 763.56 | 1.26 | 1.67 | 2.67 | 13.00 | 57.9 | 1185 | 7072 | 1865 | 397.1 | 148.3 |
| throughput-128-32 | 707.89 | 1.36 | 1.88 | 2.76 | 11.97 | 63.5 | 369 | 7072 | 1860 | 337.2 | 89.1 |
| throughput-256-16 | 474.51 | 2.00 | 2.96 | 5.97 | 14.28 | 189.5 | 365 | 6782 | 1323 | 350.8 | 101.7 |
| throughput-256-32 | 642.97 | 1.46 | 2.13 | 3.03 | 13.38 | 74.1 | 447 | 8704 | 2427 | 321.8 | 73.4 |
| tight-256-32 | 720.50 | 1.30 | 1.87 | 2.35 | 8.16 | 51.3 | 280 | 3764 | 1472 | 323.5 | 75.6 |
| throughput-512-32 | 561.06 | 1.68 | 2.49 | 3.40 | 12.27 | 87.1 | 561 | 10180 | 2881 | 296.5 | 48.1 |
| throughput-1024-32 | 520.36 | 1.76 | 2.93 | 3.95 | 14.35 | 99.8 | 639 | 12924 | 3683 | 302.2 | 53.6 |
| throughput-2048-32 | 462.69 | 1.93 | 3.71 | 4.91 | 14.72 | 114.2 | 678 | 15132 | 4240 | 316.5 | 67.6 |
| pacing-256-32 | 60.01 | 16.69 | 18.40 | 18.79 | 19.62 | 74.1 | 511 | 8704 | 2425 | 361.5 | 112.7 |
| wayland-256-32 | 59.93 | 16.70 | 18.29 | 18.58 | 33.19 | 74.3 | 1642 | 8704 | 2424 | 388.1 | 104.0 |
| fullscreen-256-32 | 60.01 | 16.66 | 17.25 | 17.60 | 17.79 | 71.1 | 633 | 8704 | 2417 | 315.6 | 67.1 |
| soak | 59.99 | 16.68 | 18.48 | 18.88 | 46.69 | 45.0 | 516 | 8704 | 4183 | 311.6 | 63.0 |

The 30-minute test finished 22,282.3 m in 107,978 frames. Seven intervals exceeded 33.33 ms and none exceeded 100 ms. P95 exceeded 16.67 ms on every synced configuration. P99 stayed below 33.33 ms on all the camera routes. The panel cannot display every unsynced engine frame. The native Wayland figure is a close resolution match. The short XWayland pacing run printed its complete result before its supervising shell terminated with signal 15. The uninterrupted long run and both alternate display runs exited successfully.

**Choice.** At 256 m, 32³ cut draws by 61% compared with 16³, lowered P99 and used less incremental RSS. It took longer to load and queued more tasks. A 48-sample inner band improved throughput but shrank the region available for local collision and editing. Retain 64 samples while testing fast movement. The 64 and 128 m requests loaded the same data count. The 256 m preset adds a fourth level at modest frame cost. Higher requests were feasible in this synthetic test, with increasing draws and task counts. These are distance budgets. Fog and a simple field make this a poor proxy for richly populated long sightlines.

The 64 m run came first after shading changes. Cold setup and native pool size can dominate memory differences. See [memory measurements](TERRAIN_MEMORY.md). The aerial distance sweep and soak used the pointed pit, while the later synced short routes used the capped pit. No long-duration rerun after capping it.

## Graphical integration

The v2 XWayland integration run used Medium with sync at 1600 × 900. Timings are short process samples aligned to physics phases. Starting partway through a frame can inflate FPS slightly. Teleport covers six rapid alternating requests and return. Separate settled moves including ten extra physics ticks took 251–649 ms. Screenshots were taken after the individual view samples.

| Activity | Frames | FPS | p50 | p95 | p99 | Max ms |
|---|---:|---:|---:|---:|---:|---:|
| Walk across zero | 120 | 60.67 | 16.62 | 19.14 | 19.45 | 19.65 |
| Sprint | 480 | 60.13 | 16.68 | 18.76 | 19.70 | 20.42 |
| Rapid rotation and reversal | 240 | 60.24 | 16.70 | 18.35 | 19.42 | 19.76 |
| Summit | 60 | 61.04 | 16.70 | 18.30 | 18.73 | 18.73 |
| Underground | 60 | 60.84 | 16.63 | 18.28 | 19.58 | 19.58 |
| 60 alternating boundary edits | 260 | 60.24 | 16.71 | 18.90 | 19.32 | 19.59 |
| Rapid teleport | 69 | 61.22 | 16.74 | 18.70 | 24.49 | 24.49 |

The following are milliseconds. The first three timing columns average 20 synchronous padded block calls after warm-up at native origin (0,16,0). Different block sizes cover different volumes. Generation throughput here is about 1,637 and 440 padded blocks/s respectively. Live worker job times are unavailable. CPU includes history capture. Collision is request to first matching physics ray, including polling delay. The last four columns are single observations on fresh volumes.

| Mesh | Generate | Mesh | Trimesh shape | Dig CPU | Fill CPU | Dig collision | Fill collision |
|---|---:|---:|---:|---:|---:|---:|---:|
| 16³ | 0.61 | 0.51 | 1.38 | 7.65 | 0.85 | 21.23 | 33.58 |
| 32³ | 2.27 | 2.06 | 2.94 | 4.21 | 1.59 | 43.79 | 33.34 |

Initial 32³ spawn took 551 ms. The first cut and mound changed collision in 47.96 and 33.48 ms. Subsequent saves took 117 and 103 ms. Both databases measured 73,728 bytes each, excluding work file and metadata. A fresh process restored the player and collision in 559 ms. No general latency guarantee follows from these probes. Both mesh sizes passed the same boundary ray tests. Visual inspection focused on 32³. A matched artifact survey of both sizes is still needed.
