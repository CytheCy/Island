# Stage 4B · Graphical measurements

Fedora 45 KDE, Core Ultra 7 155U, integrated Intel Graphics MTL, Mesa 26.3.2, Compatibility OpenGL 4.6, Godot 4.8.stable.official.6b1d9928d and the pinned Voxel Tools extension. Timed windows use XWayland at 1600 × 900, full scale, Medium, 72° vertical FOV, seed 158, default graphics and a 1,024 m viewer request. The tests report engine frames per elapsed monotonic second and nearest-rank process intervals. CPU, driver, presentation and scheduling delays are included. The 60 Hz panel cannot display every uncapped frame.

## Matched sweep

December 30, Balanced on battery. Each of Close, Shore, Creek, Summit and Cliff warmed up for 50 frames per treatment, then supplied 240 timed samples at identical camera poses. No capture readback ran in the timed loop. Both shaders used Salish daylight. The 4A.1 path used its original art quality 2. The 4B path used Medium. The same process retained the shared study assets for both columns.

| Ground | Sync | FPS | P50 ms | P95 ms | P99 ms | Peak ms |
|---|---|---:|---:|---:|---:|---:|
| 4A.1 | On | 59.74 | 16.634 | 17.508 | 17.962 | 116.173 |
| 4B | On | 60.00 | 16.621 | 17.476 | 17.883 | 18.703 |
| 4A.1 | Off | 269.81 | 3.476 | 5.155 | 6.011 | 123.543 |
| 4B | Off | 224.51 | 4.360 | 6.236 | 6.928 | 7.491 |

**4B retained 83.2% of matched throughput** at an additional 0.748 ms per mean uncapped interval. The previously published 275.87 FPS gives 81.4%. The 4A.1 Shore interval over 100 ms occurred in both passes. The table retains it. As a sensitivity check, dropping that single uncapped frame would yield 277.29 FPS and 81.0% retention. Run order, thermal variation and a single pass limit precision.

Both treatments averaged 92.16, 143.23, 188.52, 167.53 and 170.21 draw calls across those respective sites. Corresponding primitive counts also matched. The texture counter held at 46,248,967 bytes, or 44.1 MiB, across both treatments. Both sets were resident during switches. The additional 4B texture payload is about 22.33 MiB including mips on a v4 island, plus CPU resources and overhead. See [memory accounting](MATERIAL_GENERATION.md).

## Feature probes

One uncapped Close sweep per setting. These probes provide whole-frame comparisons, including dynamic control paths. Turning off a visible contribution can leave sampling and arithmetic in compiled code. Differences of a few FPS and reversals of order are inconclusive.

| Setting | FPS | P50 ms | P95 ms |
|---|---:|---:|---:|
| Reference | 268.90 | 3.528 | 4.969 |
| Medium | 214.91 | 4.478 | 5.923 |
| Low | 220.18 | 4.325 | 5.833 |
| High | 205.47 | 4.702 | 6.046 |
| Without normal perturbation | 215.49 | 4.434 | 5.803 |
| Fixed roughness | 213.29 | 4.509 | 5.948 |
| Neutral regional environment and dry mask | 212.57 | 4.501 | 5.905 |
| Linear grass and gravel contacts | 214.09 | 4.456 | 5.909 |
| Skip close sampling and shading | 229.25 | 4.141 | 5.646 |
| Add triplanar mark sampling | 207.49 | 4.599 | 6.025 |
| Zero multiscale wash contribution | 212.68 | 4.475 | 5.977 |
| Zero geometric aggregate accent | 210.90 | 4.527 | 5.985 |
| Remove 32 m evaluation cutoff, retain fade | 212.85 | 4.492 | 5.919 |

Skipping the close path gave the largest saving on this view, about 0.29 ms per mean frame. Medium keeps mipmaps and a conditional second scale of stones. High buys finer breakup with two additional reads. The triplanar test blends three mark projections while retaining the existing mineral path. Production chooses a vertical plane on banks and a ground plane on turf. The noise field is baked. Neutralizing the wash or environment measures the cost of applying those signals, with no claim to isolate a texture fetch. The close view is a weak test of the distant cutoff.

## First use and repeated switches

An isolated Godot and Mesa cache launch reached first mesh count at 0.721 s and prepared settlement at 3.218 s. Preparation included 85.9 ms for the detail resources and 24.3 ms for the extra maps. The first 601 walking intervals peaked at 26.077 ms. The short cold run reached 339.6 MiB incremental process HWM. That includes cache and process costs. It cannot measure just the ground textures.

Switching manually from Original to Salish took **1.778 s** through the first draw with fresh caches, versus the published 1.488 s. Submission took 15.0 ms. The equivalent existing-cache switch took 216 ms including 17.4 ms of submission. First use of the earlier styled shader later in the cold sequence took 1.307 s. Most delay was between submission and draw completion, consistent with first use of a different shader program. These timers include driver, rendering and presentation. No isolated GLSL compilation timer was available. Starting directly in production Salish moves this work into entry. A cold manual switch can still interrupt play.

In 106 changes cycling through the six styles, the 100 after the initial circuit had warm submission P50/P95 of 8.788/15.876 ms and through-draw P50/P95 of 16.529/22.351 ms. The earlier published submission median was 0.293 ms. Switching between the two styled programs now replaces the volume material and its per-block copies. Changes within the old shared shader still submitted in fractions of a millisecond. Slider changes reuse the live table. Warm switch RSS held at 412,664 KiB from switch 3 to 106.

Twenty graphical visits across seeds 155–174 on December 29 tested expansion, selection, floor contact and cleanup. Median integration was 404 ms, lab setup 14.2 ms, first mesh count 646 ms and settlement 2.181 s after expansion. Post-exit RSS after visits 1, 5, 10, 15 and 20 was 386.5, 451.3, 451.7, 475.9 and 444.2 MiB. The reference to each presentation and each support texture cleared. Worker queues and used voxel bytes drained. Resident pools and driver memory remained. The later slope adjustment was followed by another ten graphical island visits in the gallery. These runs do not establish a long-term leak bound.

## Uninterrupted 30-minute traversal

December 30 from 07:36:27 to 08:06:37 Pacific, including planning, settlement and exit. A single graphical process measured 1,800 s. It used the Stage 4A.1 ascent, alternating walking and sprinting, repeated downward glances, automatic steering, ten planned moves, a dig and six minutes of airborne LOD streaming. Two additional moves went to a sun-facing dry hillside and the inspected sandy beach toward the end of the ground phase. The controlled route therefore differs slightly from the previous traversal. The five-site sweep above is the strictly matched cost comparison.

| Phase | Frames | FPS | P50 ms | P95 ms | P99 ms | Peak ms |
|---|---:|---:|---:|---:|---:|---:|
| Walk | 22,217 | 60.00 | 16.628 | 18.059 | 18.855 | 22.884 |
| Sprint | 54,211 | 60.00 | 16.637 | 18.144 | 18.997 | 28.799 |
| Ascent | 7,034 | 60.01 | 16.644 | 18.189 | 19.051 | 22.907 |
| Relocation, loading and recovery | 2,789 | 59.41 | 16.649 | 18.001 | 19.470 | 200.249 |
| Dig and follow-up | 117 | 58.94 | 16.689 | 18.365 | 21.914 | 44.155 |
| Combined ground | 86,368 | 59.98 | 16.636 | 18.120 | 18.965 | 200.249 |
| Flight | 21,596 | 59.99 | 16.628 | 17.592 | 18.007 | 77.060 |
| **4B overall** | **107,964** | **59.98** | **16.634** | **18.020** | **18.861** | **200.249** |
| [4A.1 overall](STAGE_04A1_BENCHMARKS.md) | 107,970 | 59.98 | 16.673 | 17.835 | 18.567 | 203.920 |

The 16.67 ms P95 goal remains open by 1.35 ms. No ordinary walk, sprint or climb frame exceeded 32 ms. Fourteen such intervals fell in move or recovery windows, one at the edit and one at flight entry. The largest move was to Wetland at 505.20 s with 18,952 new jobs. The maximum queue of 20,820 at Seasonal accompanied a 47.427 ms frame. The previous long Seasonal stall did not reproduce there. The counters cannot establish the cause of those pauses. There was no evidence of recurring first-draw stalls in ordinary travel.

The ascent took 117.22 s. Travel totaled 8,597 m with 327 wet frames and 1,254 loading frames. Missing support, unmeshed ground and stationary windows all recorded zero. The maximum falling gap was 1.52 m. At 684.014 s the editor reported 29.101 ms of CPU time and 69 μs for the water update. Changed collision appeared after 83.6 ms. The earlier brush and collision readings were 32.90 and 79.19 ms. The edit was on land. A wet pond edit and suppression restore have separate correctness checks.

### Preparation, memory and power

* Automatic planning took 3.490 s plus 102 ms to draw the chart. Integration after planning took 451 ms, including 254 ms of graph work and 121 ms of presentation setup. The four masks took 87.0 ms and the new environmental maps 24.6 ms within that presentation time. First nonempty mesh count took 0.668 s from entry, and prepared settlement took **2.067 s** including the extra physics ticks. The 4A.1 prepared reading was 2.388 s. Planning and thermal conditions vary considerably.
* Linux process RSS before planning was 262,716 KiB. The maximum observed HWM was 437,568 KiB. **Incremental peak was 170.8 MiB**, about 0.9 MiB above 4A.1's 169.9 MiB and below the 1 GiB terrain target. This difference includes the retained cove, worker pools, timers, driver and allocator behavior. Shared graphics allocations can overlap RSS. Do not use the difference to estimate texture size.
* At 0, 5, 10, 15, 20, 25 and 30 minutes RSS was 402,984, 408,872, 420,392, 428,556, 428,936, 437,172 and 437,568 KiB. Growth during measurement was 33.8 MiB. It includes retained frame samples and new streaming peaks. Exit RSS was 421,328 KiB. Queued jobs and used voxel bytes returned to zero. The 181 render snapshots ranged from 32 to 216 draws, median 133. Reported texture bytes at ground entry were 46,208,615.
* All 122 power samples reported Balanced, battery discharging and AC offline. Maximum sampling gap was 16 s. Battery energy declined from 20.562 to 13.633 Wh over 1,810 s, approximately 13.8 W whole-system average. The prior run reported 10.7 W. Workload and desktop activity differ. The measurements cannot isolate energy used by this shader.

## Reproduction and evidence

Run sequentially from the project root. The tests use temporary data homes. The completed run used a transient user service to keep the visible window and telemetry alive independently of the command shell. The service exited and unloaded. A previous trial ended near the 1,410 s trace. None of that trial enters the 1,800 s statistics.

```bash
./tests/ground_benchmark.sh profile
./tests/ground_benchmark.sh traversal
TAG=-b ./tests/art.sh cycles 0
./tests/ground_test.sh
TAG=-wayland ./tests/ground_test.sh --display-driver wayland --resolution 840x470
```

The local logs are `benchmarks/art/1800-5-b.log`, `power-1800-b.csv`, `ground_cost-0-{off,on}.log`, `ground_features-0.log`, `ground_switch-0{-cold,}.log`, `15-5-b-cold.log` and `cycles-0-b.log`. Under `benchmarks/ground/`, see `final-status.txt`, `series.csv`, `performance.log`, `sustained.log`, `restarts.log` and `wayground.log`. The cold test isolates Godot and Mesa caches while retaining ordinary filesystem caches. Headless runs supply no GPU measurements.
