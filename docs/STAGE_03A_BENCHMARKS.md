# Stage 3A measurements

Measured 2026-12-23 on the Core Ultra 7 155U laptop with integrated Mesa Intel Graphics MTL 26.3.2, Fedora KDE Wayland, Godot 4.8 stable and pinned Voxel Tools. XWayland, Compatibility OpenGL 4.6, 1600 × 900 window, Medium, 100% scale, 72° FOV, VSync enabled unless specified. Automated runs isolate XDG data. Percentiles use nearest rank on monotonic process intervals including presentation and scheduling. These are engine frames. No headless timings are used for graphics claims.

## Uninterrupted traversal

`./islands.sh 1800` used the final salish v1 generator, seed 155, 1024 m view request, six LODs and 32³ mesh blocks. The run started at 12:18 Pacific. All 61 readings at 30-second intervals reported AC online, battery full and balanced. An earlier development pilot was stopped before revising generation and excluded. No other graphics test ran during the sustained measurement.

| Segment | Seconds | Frames | FPS | P50 ms | P95 | P99 | Worst |
|---|---:|---:|---:|---:|---:|---:|---:|
| Ground | 1440 | 86401 | 60.00 | 16.683 | 18.779 | 19.612 | 21.265 |
| Elevated | 360 | 21601 | 60.00 | 16.709 | 18.268 | 18.640 | 26.359 |
| Complete | 1800 | 108002 | 60.00 | 16.693 | 18.654 | 19.515 | 26.359 |

The actual CharacterBody3D received forward movement with 35 seconds walking then 85 seconds sprinting per two-minute interval. Lookahead turns avoid water and excessive rises. Ground displacement summed 8,744.2 m including repeated routes. Floor contact was true on all 86,401 sampled ground frames. Travel concentrated in the north. The last six minutes move only the camera and viewer along a figure eight across ±1400 m X and ±1200 m Z at 109–221 m altitude. Phase bookkeeping and viewer relocation are included. P95 exceeded 16.67 ms. No interval exceeded 33.33 ms.

## Residency and streaming

Before planning, process RSS was 245.6 MiB with Cedar Cove loaded. After initial streaming it was 343.8 MiB. It reached 352.7 MiB at the end of walking and 356.9 MiB at the end of flight. Peak including shutdown was 357.0 MiB, approximately **111.4 MiB incremental**. This includes maps, retained cove, allocator retention, interval samples, driver and scene costs. It cannot isolate terrain bytes or all shared GPU memory.

The 181 ten-second snapshots saw 9,552–12,924 data blocks and 97–307 mesh blocks. Eleven had pending tasks. Per-frame polling saw a maximum task sum of 12,766 with 356.6 MiB RSS and 0 MiB of reported voxel pool usage at that instant. The scheduler counts include different kinds of work. Zero pool usage can occur with generated placeholders. It does not imply free queues. At shutdown the allocated pool was 39.7 MiB with zero in use and empty task counters. No direct per-job byte counter was available. These results support bounded residency over this route. Heavy edited-world traversal and longer sessions remain untested.

## Short route

`./islands.sh travel` ran on AC. Each phase covered 300 process intervals, starting at the harbor and traveling inland. Reversals change direction every 30 frames. The high view follows settled relocation.

| Phase | FPS | P50 ms | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|
| Walk, 19.68 m displacement | 60.19 | 16.670 | 18.394 | 19.428 | 19.709 |
| Sprint, 34.01 m | 60.01 | 16.603 | 18.663 | 19.394 | 19.774 |
| Reversals | 59.99 | 16.701 | 18.353 | 19.124 | 19.283 |
| Summit | 60.18 | 16.685 | 18.261 | 18.932 | 19.274 |

There were 125 nonzero transition masks in sampled active blocks and no mismatches against recomputation. Six rapid requests plus return and settling took 2.10 s including programmed waits. The viewer coalesces work.

## Generation and integration

See the [100-seed survey](ISLAND_DIVERSITY.md). Seed 155 took 696 ms to plan and 56 ms to draw in the sustained run. Starting the prepared world to a floor plus 14 additional physics frames took 1,020 ms, an upper bound for the control gate including setup. A short travel run measured 1,468 ms. Packed data with preview occupies 4.25 MiB per plan excluding scratch and dictionaries.

An XWayland integration run measured 7.32 ms brush submission including history and 45.55 ms to a changed physics ray. F5 took 123 ms. Three loads including regeneration took 1,560, 1,515 and 1,527 ms. Native Wayland with 840 × 470 requested and 1596 × 893 reported took 2,034 ms for launch including settlement, 7.84 ms brush CPU, 44.32 ms to collision, 123 ms to save and 1,959–2,045 ms per restore. The native check overlapped the headless survey. Power changed during the wider test series. These are individual observations for small local saves. Time to first changed mesh pixel was not isolated.

Run the [validation commands](ISLAND_VALIDATION.md) plus `./islands.sh 1800`. Local logs in benchmarks/ are overwritten per mode. Read /proc/self/status in KiB and divide by 1024 for MiB. Sample /sys/class/power_supply/AC0/online and /sys/firmware/acpi/platform_profile during measurement. Run each visible window separately. The original `./production.sh` and `./benchmark.sh` remain available. The latter passed all three renderers on the fixed cove, including 509.31 FPS with Compatibility and sync off. That static scene is a separate baseline.

## Frame pacing investigation

The AC control run `./islands.sh 30 --disable-vsync` used the same seed, window, renderer and view budget. Over 24 seconds of walking and six seconds of elevated streaming, it measured 365.78 engine FPS, 2.592 ms median, 4.767 ms P95 and 5.837 ms P99. The worst interval was 20.531 ms. Ground alone measured 337.46 FPS with 4.899 ms P95. This shorter trial did not follow an identical trajectory. The steering loop also changes bearing slightly per rendered frame. It establishes considerable throughput headroom. The consistent synced tail across walking, summit and reversals and much lower unsynced percentiles suggest presentation pacing contributes. Neither driver waits nor GPU execution were separately profiled. Retain quality and the player's sync preference.

On the final XWayland verification repeat, initial loading plus settlement measured 1,027 ms, dig submission 6.42 ms, changed collision 47.37 ms, save 122 ms, and alternating restores 1,576, 1,565 and 1,549 ms. The six-island gallery took 1,050–1,095 ms per launch including settlement. RSS at successive loads went from 318.8 MiB to 385.1 MiB. The pool and task checks drained at teardown, but six switches cannot distinguish allocator retention from leaks elsewhere.
