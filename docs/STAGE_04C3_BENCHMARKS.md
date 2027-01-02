# Stage 4C.3 measurements

[Decision and results](STAGE_04C3_REPORT.md) · [Timing definitions](FRAME_PACING.md) · [Travel protocol](PREDICTIVE_STREAMING.md) · [Lifetime](RESOURCE_LIFETIME.md)

## Host and controls

ASUS Zenbook S 13 UX5304MA, Core Ultra 7 155U, 14 logical processors, about 30 GiB shared system RAM, Intel MTL iGPU. Fedora 45 KDE Wayland, Linux 7.3.11-300.fc45.x86_64. Internal 2880 × 1800 panel at 60 Hz, desktop scale 1.9. Godot 4.8.stable.official.6b1d9928d standard Linux x86-64, pinned Voxel Tools 1.7x, seven general workers. Compatibility on Mesa 26.3.2 direct OpenGL 4.6. No Lenovo or dedicated GPU results here.

Unless specified, one XWayland window at 1600 × 900, 100% scale, Medium, Salish, FOV 72°, 1,024 m view. The session started on AC, then switched to battery. The early mixed-power pilot is excluded. No frequency or thermal lock. Preserve actual window dimensions, AC history and synchronization in comparisons. None of the headless measurements represent GPU work.

The initial battery route comparisons, loading experiments and proxy results below characterize the optimizations before the final landing retry. See the AC series for verification after that change. The rendering and field algorithms were unchanged by the landing correction.

The baseline is the incoming working tree including the uncommitted 4C.2 work. A private copy ran the same timing scripts with the old production files. The two builds used separate disposable data directories. A pans at the harbor twice for 15 s each in one process. G50 moves on the Village route at 50 km/h for 90 s with a private lab checkpoint at 60 s. G80 travels at 80 km/h uncapped for 20 s, checkpoint interval 10 s. Seed 158. Follow wall time, so probes do not land at identical coordinates. These are single passes. Compare these pairs separately from the [previous AC series](STAGE_04C2_BENCHMARKS.md).

## Matched terrain images

The final AC series is `gallery-1798853493791021369`. Each row measures frames with the 4C.2 pigment read and the uniform lookup on the same loaded terrain. Use the mean of two 160-frame medians per variant in control, new, new, control order, with 32 warm intervals before each. Camera transforms, FOV and seeds are in the JSONL. All four samples in each row had matching primitive counts. Capture comparison uses full-resolution PNG RGB absolute error averaged over pixels and channels on a 0–255 scale. These are uncapped wall times, including engine, driver and any scheduling delays.

| Site | Seed | Control ms | New ms | Change | RGB error |
|---|---:|---:|---:|---:|---:|
| Ground at 51 cm | 158 | 4.337 | 5.220 | +20.4% | 0 |
| Walking height | 158 | 5.104 | 4.416 | −13.5% | 0 |
| Meadow | 158 | 6.556 | 4.114 | −37.2% | 0 |
| Shore | 158 | 5.339 | 3.527 | −33.9% | 0.06068 |
| Beach | 845306 | 4.312 | 3.876 | −10.1% | 2.14362 |
| Creek | 158 | 7.792 | 8.216 | +5.4% | 0.79869 |
| Pond | 845571 | 6.266 | 5.954 | −5.0% | 0.62108 |
| Wetland district | 845306 | 8.307 | 6.947 | −16.4% | 0 |
| Cliff | 845305 | 7.406 | 5.589 | −24.5% | 0.54022 |
| Rock face | 845305 | 6.527 | 6.127 | −6.1% | 0.00003 |
| Summit | 158 | 6.080 | 5.409 | −11.0% | 0 |
| Three-stroke excavation | 158 | 4.377 | 4.108 | −6.1% | 0 |
| Island overview | 158 | 6.963 | 6.744 | −3.1% | 0 |

Eleven of thirteen pairs were faster on AC. The unweighted mean of per-view medians fell from 6.105 to 5.404 ms (11.5%). Near and Creek were slower. The new shader's two Near medians were 7.016 and 3.424 ms. At Creek they were 10.185 and 6.248 ms. Variance within a mode makes exact per-view attribution uncertain. An earlier battery trial of the same shader saw lower times in all 13 views, averaging 5.516 → 4.967 ms. No claim of a uniform speedup. Seven full-size pairs were identical in RGB.

The comparison sheets below show control on the left, current on the right. Rows follow the table. The ground marks, distant meadow transitions, coastal fade, faint mountains, strata inside the cut and individual rock shapes agree visually. The water animation phase differs, especially in the bottom of the beach pair. The wetland camera is a wide view of the district. The overview uses the existing survey fog reduction on both sides. These stills cannot rule out motion artifacts everywhere. No change to the water, texture coordinates or distance fades.

[Ground, walking, meadow, shore and beach](headroom/coast.jpg) · [Creek, pond and wetland](headroom/water.jpg) · [Cliff, rock, summit, excavation and overview](headroom/land.jpg)

## Battery comparison during development

Matched XWayland series, battery discharging, tuned balanced-battery, firmware balanced. Peak sampled package temperatures 69–79 °C across the runs. The two comparison JSON files are `comparison-1798821896944119555` under the archived control and `comparison-1798822169311751069` under the main checkout. Raw captures and machine logs stay in ignored benchmark directories.

Intervals in ms. Counts are strictly over 25, 33, 50 and 100 ms. Run is longest consecutive sequence over 25 ms. Windows give the number below 59 FPS, number of complete windows and longest under-target sequence.

| Route and build | FPS | p50 | p90 | p95 | p99 | p99.9 | Max | Counts | Run | Windows |
|---|---:|---:|---:|---:|---:|---:|---:|---|---:|---|
| A first 4C.2 | 218.26 | 4.5 | 5.076 | 5.206 | 5.691 | 6.491 | 6.862 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| A first 4C.3 | 235.62 | 4.145 | 4.715 | 4.938 | 5.948 | 7.261 | 7.353 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| A return 4C.2 | 223.91 | 4.378 | 4.969 | 5.096 | 5.715 | 6.304 | 6.602 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| A return 4C.3 | 238.47 | 4.126 | 4.695 | 4.812 | 5.552 | 6.879 | 7.302 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| G50 sync 4C.2 | 60.00 | 16.679 | 17.339 | 17.552 | 18.32 | 20.295 | 29.453 | 1 / 0 / 0 / 0 | 1 | 0 / 89 / 0 |
| G50 sync 4C.3 | 59.99 | 16.677 | 17.241 | 17.451 | 18.427 | 20.943 | 31.266 | 1 / 0 / 0 / 0 | 1 | 1 / 89 / 1 |
| G80 off 4C.2 | 200.81 | 4.786 | 5.8 | 6.474 | 8.006 | 14.921 | 25.932 | 1 / 0 / 0 / 0 | 1 | 0 / 19 / 0 |
| G80 off 4C.3 | 215.08 | 4.453 | 5.438 | 6.039 | 7.75 | 16.414 | 19.1 | 0 / 0 / 0 / 0 | 0 | 0 / 19 / 0 |
| G50 off 4C.2 | 209.90 | 4.652 | 5.561 | 5.936 | 7.464 | 15.122 | 19.54 | 0 / 0 / 0 / 0 | 0 | 0 / 89 / 0 |
| G50 off 4C.3 | 225.71 | 4.327 | 5.19 | 5.575 | 7.058 | 14.258 | 28.078 | 1 / 0 / 0 / 0 | 1 | 0 / 89 / 0 |

CPU shows scheduled main, runnable delay and whole process in percent of a logical core. DRM is aggregate client render-engine activity in percent. Physics is mean monitored ms. Script is lab main work mean / p95 in µs. Integration is detail plus rock p95 / max in µs. Jobs are peak native sum, peak main queue and maximum active workers during measurement. RSS in MiB comes from five-second traces.

| Route and build | CPU | DRM | Physics | Script | Integration | Jobs | Peak RSS |
|---|---:|---:|---:|---:|---:|---:|---:|
| A first 4C.2 | 42.4 / 0.13 / 75.6 | 96.3 | 0.63 | 34 / 50 | 942 / 1501 | 0 / 0 / 0 | 396.8 |
| A first 4C.3 | 48.8 / 0.38 / 85.0 | 95.0 | 0.59 | 34 / 51 | 902 / 1970 | 0 / 0 / 0 | 391.8 |
| A return 4C.2 | 44.2 / 0.11 / 78.8 | 96.2 | 0.77 | 34 / 48 | 910 / 1488 | 0 / 0 / 0 | 430.7 |
| A return 4C.3 | 47.7 / 0.17 / 83.3 | 96.0 | 0.86 | 37 / 55 | 858 / 1651 | 0 / 0 / 0 | 424.8 |
| G50 sync 4C.2 | 31.2 / 0.35 / 116.5 | 49.5 | 1.24 | 343 / 884 | 2105 / 5891 | 4548 / 95 / 7 | 439.1 |
| G50 sync 4C.3 | 30.8 / 0.36 / 115.8 | 45.9 | 1.45 | 338 / 917 | 1689 / 4308 | 4548 / 96 / 7 | 450.7 |
| G80 off 4C.2 | 63.7 / 0.47 / 220.2 | 92.5 | 2.63 | 173 / 297 | 1465 / 5155 | 4056 / 71 / 7 | 423.4 |
| G80 off 4C.3 | 66.2 / 0.60 / 218.4 | 91.4 | 2.69 | 168 / 284 | 1327 / 3584 | 4221 / 71 / 7 | 423.2 |
| G50 off 4C.2 | 58.9 / 0.57 / 164.5 | 93.5 | 1.27 | 168 / 269 | 1179 / 6596 | 4537 / 97 / 7 | 433.0 |
| G50 off 4C.3 | 60.3 / 0.52 / 169.7 | 92.7 | 1.65 | 163 / 252 | 1124 / 4302 | 4550 / 97 / 7 | 438.1 |

* The G50 sync main thread ran for about 5.19 → 5.13 ms per process-loop interval, with roughly 0.06 ms average runnable delay on the latter. GPU activity equivalents were 8.25 → 7.66 ms. The remaining average time includes idle and waiting. With VSync off the new G50 averaged 2.67 ms scheduled main and 4.11 ms render activity per frame at a higher frame rate. Higher clocks, different amounts of simulation per frame, scheduling and overlapping work preclude a simple subtraction for real game capacity.
* Engineering estimates against 16.67 ms using the synchronized averages leave about 11.5 ms of unscheduled main time and 9.0 ms of render-engine inactivity. Holding the [proposed reserves](PERFORMANCE_BUDGETS.md) aside leaves at most about 7.4 ms main and 5.6 ms render toward those proposed totals. These are independent screening estimates. They are unsafe as guaranteed allocations. Profile increments of 1–2 ms with real content. In particular, a checkpoint can already consume an entire frame.
* On both builds the longest synchronized G50 interval starts at 60.015–60.016 s around serialization and immediate restoration of disposable lab records. The lab timer rose to 21.19 / 22.03 ms with zero reported native backlog. The new uncapped maximum also spans that event (21.65 ms lab time). The new G80 maximum at 3.603 s had 0.223 ms of lab work and zero jobs. The cause remains unresolved. Native attach, uploads, driver sleeps, compositor scheduling and scan-out were not individually timed. The high uncapped throughput and modest runnable delay support a substantial cadence contribution to synchronized p95. Neither P99 nor maximum consistently improved.
* Synchronized G50 cumulative detail time barely moved (4,967 → 4,965 ms), while rock placement fell 917 → 593 ms and its selection timer fell 637 → 320 ms. The corresponding uncapped totals were 6,094 → 6,083, 813 → 522 and 572 → 286 ms. These include setup. The same 3,711 unique candidate cells in ABBA order cost 255.009, 130.038, 129.562 and 255.381 ms with equal dictionaries. This identifies and fixes a large cost independently of scheduling. The historical 360 → 482 ms comparison had different instrumentation and power conditions from this run. [Attribution limits](FRAME_PACING.md).
* G50 synchronized raw center misses were 88/5,401 → 74/5,400. Uncapped G50 had 281/18,892 → 319/20,314 and G80 had 76/4,017 → 88/4,302. In every case all raw misses recovered via exact retries, all independent miss-site sweeps hit and zero locations were unmeshed. Counts vary with frame timing. A raw miss stays in the log even if the retry succeeds.

## Secondary timing and loading

A separate G50 pass with viewport timing enabled (20 s, off, no checkpoint reached) averaged 217.41 FPS, 6.049 ms p95, 1.889 ms measured viewport render CPU and 4.157 ms viewport GPU. DRM was 91.9%, equivalent to 4.23 ms per frame. The render timers measure that viewport only. Never combine them with scheduled main as if they were exclusive. With this evidence the uncapped terrain workload appears largely render constrained.

Uncapped A in a new process used a temporary empty Mesa and XDG cache directory, then the same directory again. Plan construction took 3.31 / 3.73 s. From starting production to playable took 3.97 / 2.73 s, to lab setup 5.95 / 2.90 s, both excluding plan construction. Timed peak RSS was 528 / 388 MiB. Post-warm FPS 234.81 / 232.06, p95 5.003 / 4.937 ms. These are cache sensitivities, including driver compilation and allocations. OS file caches and existing Godot imports remained live.

Native Wayland A requested 1600 × 900 and received 3040 × 1710. A ten-second off pilot during concurrent correctness work averaged 81.07 FPS, p95 14.95 ms. Separate AC 15 s trials measured 95.23 FPS, p95 12.04 ms there and 255.21 FPS, p95 4.58 ms at XWayland 1600 × 900. Different resolution and background load rule out a backend ranking. Cedar Cove Compatibility smoke ran 480.46 FPS, p95 2.77 ms uncapped during concurrent checks. Its scene is much cheaper.

## Artificial load

[Fixture definitions](WORLD_BENCHMARK_LAB.md) describe what these rows submit. Each ran uncapped for 15 s on battery. Draws and primitives are frame averages. Script is mean timed lab work. All had zero intervals over 25 ms and no complete second below 59 FPS.

| Case | FPS | p95 ms | p99 ms | Max ms | Script µs | Draws | Primitives | DRM % | Peak MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| B canopy and opaque ground | 191.01 | 5.920 | 6.487 | 8.342 | 79 | 186 | 1,638,798 | 96.4 | 480 |
| B proxy shadows off | 213.51 | 5.310 | 5.708 | 7.827 | 72 | 181 | 946,668 | 96.2 | 427 |
| C mixed | 282.45 | 4.669 | 5.447 | 7.810 | 87 | 286 | 533,276 | 89.4 | 437 |
| D clustered | 287.85 | 4.797 | 5.651 | 8.332 | 86 | 542 | 684,026 | 89.1 | 437 |
| E busy | 207.94 | 7.100 | 8.466 | 11.880 | 164 | 756 | 918,314 | 82.4 | 436 |
| F 400 props, four lights | 107.95 | 12.366 | 14.359 | 16.406 | 90 | 1,863 | 509,230 | 68.2 | 480 |
| F no local lights | 233.13 | 6.020 | 7.012 | 8.724 | 68 | 1,081 | 452,429 | 79.8 | 413 |
| H combined stress | 183.03 | 8.622 | 10.555 | 16.978 | 315 | 1,050 | 1,429,089 | 85.5 | 445 |
| Planning mix | 227.28 | 5.991 | 6.955 | 10.009 | 80 | 1,018 | 729,881 | 82.8 | 439 |

The planning mix uses C with 150 shells and 100,000 crop sites. Totals of 50,000 trees, 300,000 smaller plants and 100,000 crop sites drive regional placement density. Only active regions are built. The lab registers 300 humans, 500 animals, 100 robots, 150 vehicles, 30 boats and 10,000 household objects. It pins 5 people, 24 animals, 4 machines and 4 traffic proxies and submits 90 canopy and 4,000 ground instances. None of the 150 shells has a working interior or path network. Capture inspection showed simple repeated surfaces, dense stress geometry and an overbright box-filled interior. View occlusion and scene placement change across cases. F without lights also removes the first light's shadow. Matching B only changes proxy shadow eligibility. There is no production capacity claim.

A concurrent headless record test with 50,000 rows used 1,450,080 serialized bytes. The simplified update took 10.74 ms for all, 0.063 ms for 256 and 0.015 ms for 64. Restore took 23.76 ms. Five hundred small regional path queries took 57.6 ms. Keep spatial activation, event delivery and incremental navigation, and measure independent room visibility and local light counts using final content. Preserve stable IDs, remote events and shared time through visual unload. Do not promote these counts to limits.

## Forward readiness

The headless seed 158 stress test ran alongside the graphical re-entry series and additional CPU checks on AC. Four opposing one-second legs per speed use 60 physics samples each, four wheels per station and one metre progress out to the exact level stop. The 14.4 and 25.2 rows use walking and sprint speeds for comparison. Counts give **outside the local mesh gate / downward sweeps missing after passing the gate**. Neither count is filled by a neighbor or fallback. Band is in samples. See the [single-viewer setup](PREDICTIVE_STREAMING.md) and [braking assumptions](TRAVEL_SAFETY.md).

| km/h | Stop m | Wheel samples per column | 64 center | 64 lead | 96 center | 96 lead | 128 center | 128 lead |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | 1.62 | 2,880 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| 14.4 | 2.73 | 3,840 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| 25 | 6.45 | 7,680 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| 25.2 | 6.53 | 7,680 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| 40 | 14.18 | 15,360 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| 50 | 20.94 | 21,120 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| 65 | 33.49 | 33,600 | 68/0 | 1,210/720 | 0/0 | 0/0 | 0/0 | 0/0 |
| 80 | 48.93 | 48,000 | 5,016/0 | 15,918/5,313 | 840/459 | 140/20 | 0/0 | 0/0 |
| 100 | 74.02 | 72,960 | 32,652/1,194 | 40,780/6,118 | 17,556/2,103 | 16,560/3,639 | 9,994/2,200 | 5,820/2,721 |
| Highest complete sampled speed | | | **50** | **50** | **65** | **65** | **80** | **80** |

At 80 km/h the minimum verified prefixes for these six configurations were 29, 4, 41, 44, 48.93 and 48.93 m. Corresponding level speed equivalents were 60.0, 18.5, 72.6, 75.5, 80 and 80 km/h, capped at the tested distance. The 96 lead case reduced failed observations from 1,299 to 160, with no losses during the final 20 ticks of each leg. The lead reached 12 m. Peak native tasks went from 1,147 to 3,152. The production-sized 64 lead was particularly vulnerable on reversal, with up to 5,237 tasks. All six kept immediate wheel support. The 128 case requested no lead at 80 and had 33,048 data blocks against 17,128–17,271 at 64 and 20,216–22,120 at 96. **Keep normal walking centered at 64.** No result establishes a continuously safe vehicle speed on arbitrary ground.

| Band | Initial observation | First data / mesh / wheel hit ms | Landing ms | Mesh / data blocks at release |
|---|---|---:|---:|---:|
| 64 | pending data | 14 / 145 / 332 | 932 | 318 / 17,128 |
| 96 | supported | 14 / 14 / 14 | 966 | 358 / 20,216 |
| 128 | supported | 26 / 26 / 26 | 1,799 | 481 / 33,048 |

The larger bands already covered the transfer target. Only the first row demonstrates a cold local request. An editable area can precede the mesh by 131 ms and a passing mesh gate can precede the wheel hit by another 187 ms on this visit. These are observed readiness gaps with other CPU work, including sampling delay. Do not equate them to native worker duration.

* On the accelerating square with four 90° turns, observed grades ranged from −26.8% to +53.5%. All centers had a hit. Pending collision stopped 8 / 7 of 24 corridors at 64 (center / lead), 3 / 2 at 96 and 0 / 0 at 128. Obstructions stopped 14 / 15, 16 / 16 and 16 / 16 respectively. Brake recommendations occurred 19 / 18, 16 / 16 and 16 / 16 times. Larger streaming requests cannot remove physical obstacles.
* Starting on the level fixture, overlapping quarter-metre probes and continuous clearance casts passed the full stop through **65 km/h** on the eastbound test line. At 80 the surface continued over 48.93 m but included a 6.7% descent, limiting the equivalent to 75.9 km/h. At 100 the corridor stopped at an obstacle at 64.5 m. Separate 12 m pedestrian and wheel paths passed in four directions. At the real Village origin the four 50 m wheel probes stopped after 29, 0, 0.5 and 38.5 m. A long probe took up to 82.4 ms in this stressed run. Reuse verified segments with explicit invalidation and split work before any per-tick adoption.
* The one-cell land strip yielded 12 supported and 37 water columns. The creek yielded 32 supported, 14 water and 3 obstacles. Cliff samples yielded 17 supported and 32 obstacles. These 49-column transects test classification. No high-speed crossing was attempted.
* The headless contact suite passed 2,564 flat rays and sweeps. At seams 114 of 8,192 raw center rays missed, all 114 exact retries hit, and zero sweeps failed. The stationary sample held 600/600. A dig and fill published in 4 / 10 ms headlessly and 33 / 19 ms graphically. The gap, rise, thin roof, 45 cuts, history bound, saved excavation and two restores passed. The delayed landing survived four physics ticks with collision masked and restored the original transform. The early edit test deferred 147 attempts after local mesh before accepting one stroke. Undo restored solid terrain. Across ten islands 96 active rocks had all 480 contacts within tolerance and every sampled mesh crossed the surface.

## Rendering sensitivity

A separate seed 158 diagnostic on AC, balanced, XWayland at the reference size ran 32 warm and 160 timed intervals per mode. Each row except the controls changes one part of a temporary graph or hides a group. Values are whole-frame medians in ms, uncapped. The two full rows bracket the sequence.

| Control or omission | Close | Shore | Rock |
|---|---:|---:|---:|
| Full | 5.017 | 3.639 | 4.678 |
| Ground objects | 4.328 | 2.918 | 4.449 |
| Boulders | 4.616 | 3.521 | 4.660 |
| Sun shadows | 4.184 | 3.210 | 4.360 |
| Ocean | 4.547 | 3.650 | 5.379 |
| Freshwater | 4.533 | 3.387 | 4.704 |
| Sky | 4.344 | 3.255 | 4.574 |
| Geological finish | 4.299 | 3.292 | 4.042 |
| Near marks and relief branch | 4.162 | 3.056 | 4.021 |
| Grass and gravel edge shaping | 4.547 | 3.366 | 4.504 |
| Flat fragment using vertex tint | 1.985 | 2.109 | 2.179 |
| All terrain | 1.208 | 1.282 | 1.106 |
| Full repeat | 4.548 | 3.582 | 4.524 |

The flat fragment retained geometry and reduced cost substantially even against the faster repeat. It loses the intended surface. Near marks and cliff finish have measurable costs in some views. Preserve both. Hiding the sea sometimes exposes expensive seabed fragments, and removing all terrain changes depth coverage. Overdraw, texture bandwidth, surface lighting, shader noise and material blending cannot be separated by subtraction here. The pigments trial above isolates one repeated read common to multiple paths and preserves the independent live profile rows. Avoid extra material variants or per-vertex replacements for derivative or world-space detail without further [image and timing checks](RENDERING_PERFORMANCE.md).

## Generator and checkpoint fidelity

The unchanged generation graph produced 2,483 buffers and 111,080,634 raw bytes. `cmp` against the retained 4C.2 corrected stream succeeded. SHA-256 `9547ce0703f4faba59c0500b1ba6749c98309073ad99fb1f2b2c2b926f71fbc9`. [Coverage](GENERATOR_PERFORMANCE.md) includes all six LODs, overlapping signed requests, shore, cliff, air, solid, summit and available freshwater anchors. V1–5 use 155 and 158. V4 and v5 add 845305, 845306, 845310, 845530, 845571, 845643, 845626 and 723520. The separate restart suite passed five writes and five reads, including raw decompressed edited samples and exact pose. No version or storage migration.

On battery an unpinned substitution trial drifted from 10.338 to 20.729 ms even on unchanged controls. Two of six v5 cliff probes were also over 20 ms. Repeated on AC, balanced, logical CPU 0 only, to reduce variation on this hybrid CPU. Power also changed, so migration alone cannot explain the earlier difference. The controls below are seed 845305 v5, 35³ cliff buffer at LOD0. Discard one call, then take the lower median and p95 of 20 calls. Times in ms.

| Variant | Median | p95 |
|---|---:|---:|
| Full | 10.899 | 11.074 |
| Replace fold | 9.795 | 10.035 |
| Replace rib | 10.169 | 10.349 |
| Replace grain | 10.364 | 10.679 |
| Replace all three noise inputs | 8.670 | 8.914 |
| Replace resistance | 9.484 | 9.675 |
| Replace freedom | 9.904 | 10.083 |
| Replace both regional maps | 8.140 | 8.173 |
| Replace deposit | 11.513 | 12.175 |
| Replace soil cover | 9.633 | 9.912 |
| Replace grade | 9.549 | 9.770 |
| Replace images except height | 5.510 | 5.652 |
| Omit material output | 8.400 | 8.662 |
| Disable optimized execution map | 12.573 | 12.794 |
| Disable XZ cache | 10.850 | 11.004 |
| Full repeat | 10.866 | 10.980 |

Image sampling and transformed noise are important. These substitutions alter fields, clipping and execution paths. The deposit substitution even increased elapsed time. No diagnostic substitution qualifies as an optimization. Leave the execution map, XZ option, native uniform rejection, coordinate system and arithmetic intact. See the [separate native investigation proposal](GENERATOR_PERFORMANCE.md).

Across the six cliff anchors 845305, 845310, 158, 845306, 845643 and 845571, median five-call LOD0 times on logical CPU 0 were **6.294 ms v4 and 10.884 ms v5**, a 1.73× ratio. The rock probe requests the two graph versions over a common character plan. The fidelity test independently constructs each production planner.

## Visit lifetime

[Thirty complete visits and exits](RESOURCE_LIFETIME.md) on AC returned every checked ownership reference, native used count and job queue to the expected state. Comparable empty RSS endpoints at 10, 20 and 30 were 423.77, 424.56 and 425.17 MiB. Peak settled incremental RSS above the initial pre-plan value was 198.97 MiB. The pool retained 11.99 MiB. Static memory at the last exit was 112.67 MiB. The rise from the pre-plan menu includes retained, unattributed anonymous pages. Keep measuring them when representative assets arrive.

## Final AC comparison

After both landing corrections, ran the entire matched pair again on AC, tuned and firmware balanced. Same executable, extension, routes, scale, XWayland and display as above. No concurrent benchmark. Comparison exports `comparison-1798852959760625388` and `comparison-1798853226628838751`. Package sensor maxima across visits ranged from 78 to 100 °C. The peak reading was in the updated synchronized G50. Clock rates, thermal behavior and the compositor were uncontrolled. Use these as directional single-pair results.

Milliseconds, threshold counts above 25 / 33 / 50 / 100 ms, longest sequence over 25 ms and below-59 windows / total windows / longest sequence.

| Route and build | FPS | p50 | p90 | p95 | p99 | p99.9 | Max | Counts | Run | Windows |
|---|---:|---:|---:|---:|---:|---:|---:|---|---:|---|
| A first 4C.2 | 235.96 | 4.108 | 4.658 | 4.829 | 6.579 | 7.687 | 7.827 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| A first 4C.3 | 252.49 | 3.825 | 4.364 | 4.552 | 6.022 | 7.514 | 8.784 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| A return 4C.2 | 232.69 | 4.157 | 4.743 | 4.977 | 5.49 | 6.338 | 6.982 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| A return 4C.3 | 249.75 | 3.875 | 4.438 | 4.683 | 5.328 | 7.26 | 7.767 | 0 / 0 / 0 / 0 | 0 | 0 / 14 / 0 |
| G50 sync 4C.2 | 59.97 | 16.678 | 17.183 | 17.359 | 17.794 | 19.617 | 33.698 | 2 / 1 / 0 / 0 | 1 | 1 / 89 / 1 |
| G50 sync 4C.3 | 59.99 | 16.671 | 17.089 | 17.252 | 17.722 | 18.707 | 28.644 | 1 / 0 / 0 / 0 | 1 | 0 / 89 / 0 |
| G80 off 4C.2 | 211.19 | 4.518 | 5.776 | 6.346 | 7.739 | 10.208 | 17.132 | 0 / 0 / 0 / 0 | 0 | 0 / 19 / 0 |
| G80 off 4C.3 | 230.04 | 4.173 | 5.289 | 5.791 | 7.743 | 10.3 | 14.271 | 0 / 0 / 0 / 0 | 0 | 0 / 19 / 0 |
| G50 off 4C.2 | 203.25 | 4.779 | 5.891 | 6.389 | 8.12 | 13.224 | 21.993 | 0 / 0 / 0 / 0 | 0 | 0 / 89 / 0 |
| G50 off 4C.3 | 210.24 | 4.584 | 5.71 | 6.357 | 8.712 | 12.903 | 19.621 | 0 / 0 / 0 / 0 | 0 | 0 / 89 / 0 |

CPU is main runtime / runnable delay / whole process %. Physics in ms, script mean / p95 and integration p95 / max in µs, native total / main jobs / active workers, RSS in MiB.

| Route and build | CPU | DRM | Physics | Script | Integration | Jobs | Peak RSS |
|---|---:|---:|---:|---:|---:|---:|---:|
| A first 4C.2 | 58.4 / 0.36 / 95.1 | 96.5 | 1.05 | 44 / 63 | 805 / 1379 | 0 / 0 / 0 | 390.6 |
| A first 4C.3 | 61.3 / 0.28 / 98.0 | 96.1 | 0.63 | 43 / 62 | 807 / 1203 | 0 / 0 / 0 | 388.3 |
| A return 4C.2 | 53.7 / 0.17 / 88.4 | 96.4 | 0.42 | 41 / 65 | 872 / 1621 | 0 / 0 / 0 | 424.4 |
| A return 4C.3 | 62.8 / 0.25 / 101.0 | 95.8 | 0.66 | 45 / 65 | 831 / 1482 | 0 / 0 / 0 | 423.3 |
| G50 sync 4C.2 | 21.0 / 0.17 / 87.3 | 50.0 | 0.95 | 232 / 651 | 1618 / 4086 | 4558 / 97 / 7 | 458.7 |
| G50 sync 4C.3 | 18.0 / 0.15 / 83.7 | 46.6 | 0.94 | 206 / 568 | 1208 / 3610 | 4541 / 97 / 7 | 460.6 |
| G80 off 4C.2 | 39.5 / 0.33 / 180.2 | 95.6 | 2.08 | 104 / 220 | 1143 / 3317 | 4262 / 71 / 7 | 423.9 |
| G80 off 4C.3 | 45.2 / 0.41 / 197.5 | 94.9 | 2.45 | 107 / 210 | 1107 / 3433 | 4270 / 71 / 7 | 424.3 |
| G50 off 4C.2 | 53.3 / 0.51 / 172.4 | 94.0 | 1.21 | 159 / 285 | 1156 / 6055 | 4546 / 97 / 7 | 436.6 |
| G50 off 4C.3 | 52.5 / 0.61 / 167.1 | 93.8 | 1.16 | 154 / 276 | 1098 / 5931 | 4547 / 97 / 7 | 429.8 |

* G50 sync sustained 59.99 FPS. The only frame above 25 ms started at 218 ms with 50 pending jobs and 187 µs of lab work. The control maximum was at 132 ms with 130 jobs. Neither establishes which upload or presentation boundary delayed the frame. Uncapped G50 maxima spanned the 60 s lab checkpoint on both builds, with 16.89 and 14.85 ms lab work. Uncapped G50 throughput rose 3.4% but P99 rose 7.3%. G80 throughput rose 8.9%, P95 fell 8.7% and P99 was essentially unchanged.
* Synchronized detail service fell from 3,953 to 3,107 ms cumulative and boulders from 561 to 308 ms, including candidate selection 401 → 179 ms. Uncapped detail 5,645 → 5,410, rocks 733 → 471, selection 537 → 268 ms. G80 detail went the other way (1,554 → 1,675 ms). No detail service algorithm was changed in this stage. Use the isolated rock replay for attribution. The short G50 selection saving averages only 0.041 ms per synchronized frame. Work occurs in bursts.
* G50 scheduled main time per synchronized frame was approximately 3.50 → 3.01 ms, runnable delay around 0.025 ms on the latter, and DRM activity 8.33 → 7.78 ms. Uncapped, the new G50 averaged about 2.50 / 4.46 ms main / render activity. As a planning estimate, 12.5 − 3.01 ≈ 9.5 ms main and 13.3 − 7.78 ≈ 5.5 ms render remain toward the proposed independent subtotals at the observed sync operating point. The estimates overlap. They are not guaranteed budgets for busy frames. Physics, integration and submission are already in the operating profile. Keep the reserve and remeasure with each new workload.
* G50 sync had 93/5,398 → 79/5,399 raw misses, G50 off 287/18,293 → 295/18,922 and G80 off 81/4,224 → 88/4,601. All miss sites had an exact retry and independent sweep hit. No unmeshed center or unresolved shape miss occurred. Startup meshing ranged 240–271 ms and initial drain 1,745–2,204 ms for the new runs. Playable after production start took 2.39–2.99 s excluding plan generation. All five reported up to 18,136 native tasks during entry. The smaller moving peaks in the table exclude startup.

## Final endurance and graphical checks

The 30-minute run used the actual controller, v5 seed 158 Salish Medium, Compatibility at 1600 × 900, XWayland, full scale and VSync. One uninterrupted 1,800.00054 s sample, 107,853 frames. All 122 power samples were on AC, balanced. It started charging and reached full. The command produced `benchmarks/art/1800-5-c3.log` and `power-1800-c3.csv`. Display intervals below refer to process cadence. There are no hardware present timestamps.

| Phase | Frames | FPS | p50 ms | p95 ms | p99 ms | Max ms |
|---|---:|---:|---:|---:|---:|---:|
| Whole | 107,853 | 59.92 | 16.661 | 17.975 | 18.884 | 42.728 |
| Ground, first 24 min | 86,258 | 59.90 | 16.659 | 18.109 | 18.984 | 42.728 |
| Walk | 21,718 | 59.94 | 16.655 | 18.058 | 18.865 | 34.407 |
| Sprint | 53,296 | 59.91 | 16.660 | 18.122 | 18.998 | 39.736 |
| Climb | 7,058 | 59.81 | 16.670 | 18.278 | 19.098 | 35.299 |
| Transfer windows | 4,066 | 59.83 | 16.659 | 17.897 | 19.326 | 42.728 |
| Edit window | 120 | 60.03 | 16.580 | 18.270 | 19.090 | 19.686 |
| Aerial, last 6 min | 21,595 | 59.98 | 16.666 | 17.305 | 17.661 | 33.821 |

Whole-run p90 17.557 ms and p99.9 28.295 ms. Over 25 / 33 / 50 / 100 ms counts were 128 / 47 / 0 / 0. Longest run over 25 ms was three. Of 1,786 complete windows, 37 were below 59 FPS, longest sequence three. The two largest intervals occurred during transfer windows about 400 and 945 seconds in, with 143 and 15,835 native tasks. Of 62 logged intervals over 32 ms, 21 had no jobs at the sample. The queue alone does not explain pacing. The older 4C.2 long survey and G50 endurance are different camera workloads.

The controller logged 8,416 m of route travel, a summit at 118 s, a roof passage, a jump onto a physical boulder, excavation at that boulder, undo, redo, 15 reversals, and 13 visits including creek, pond, wetland, valley, harbor and gravel. The dedicated boulder detour registered a landing independently of the ordinary movement loop's zero extra jump requests. A later dig at 684 s took 7.65 ms of brush CPU and 49.62 ms to observe changed collision, followed by successful history reversal and replay. There were 389 wet and 1,950 loading frames. During 946 off-floor physics samples outside loading, 504 were over steep ground, maximum gap was 1.19 m, zero center misses, zero no-support, zero unmeshed and zero below-surface samples. No assertion or recovery failure.

The graphical detail suite also passed the standard v4 five-view profile, density stress, full-panel check, ten gallery entries, and Sand and Close motion sequences. Medium over 1,200 measured frames ran 202.21 FPS off (p95 6.782 ms), 60.00 FPS on (17.237 ms) and 84.00 FPS at 2880 × 1800 fullscreen off (16.132 ms). The latter is a separate resolution. Inspected settings, production fixtures, corridor, beach and grass motion frames, the 13 matched pairs, proxy captures and survey start. The final legend fits and the ground objects retain the expected relative scale in motion. Historical docs/details files were left intact by running the gallery and motion jobs in a disposable copy.

## Regression and run history

* Final headless and graphical production, controller smoke, settings restart, Terrain Lab, World Lab, rock forms, character, island verification, ground edit and restart tests passed across the work. The corrected controller and editor passed separate-process restarts on all five versions, headless and graphical contact, graphical production, ground and island verification and three successive uncapped rock write/read pairs. All three reproduced the initial cliff snapshot after a round trip and restored 13 remaining near rocks after the edit. Graphics changes were tested while standing on a physical boulder. No personal island was opened.
* An early claims script had a name collision and type inference error. Those were corrected before taking any timings. Initial production graphical edits were refused twice under concurrent work. One excavation gallery stopped on an early edit assertion. A second produced a missing LOD4 destination on native edit propagation. Even with ancestors present, a cold cut could leave undo blocked past ten seconds. Added ancestor checks and a quiet interval on abrupt viewer jumps. The first implementation imposed another wait on a completed landing and a restart assertion failed. A direct-to-pond test also attempted to write before the new guard opened. Shared the normal quiet gate and made the direct camera fixture wait. The stalled fixture was terminated and both suites passed on rerun. Rejected strokes are checked for unchanged history.
* A v4 uncapped stress launch reported no safe ground at the harbor after queue drain. The first correction held the pose for missing collision. A subsequent graphical cliff revisit had a different nearby rock snapshot and the script timed out after its assertion. The exact original difference was not logged. Caching a rejected candidate before physics publication remained possible. Extended the gate to six distinct quiet physics ticks and delayed rock selection with the center probe. Kept the equality requirement, added failure logging and repeated the tests under load. The simulated missing collision, repeated cliff restores and previously failing profile all passed. A short wait cannot provide a native revision number.
* One re-entry run ended after 26 exits and its subsequent omission run ended before sampling. Neither established a cause or contributed results. A later profiling shell terminated during its first detail pass. A separate temporary desktop job repeated profile, gallery, motion, traversal and exploration sequentially. Dormant queue wrappers were retired. No partial or spliced timing was used. Development-only cold/warm, omission, proxy and battery studies are identified separately from the final AC runs.

## Additional exploration

The separate ten-minute synchronized 80 km/h camera survey started on AC, balanced, XWayland 1600 × 900 and remained on AC. It covered 13.33 km and 156 route bins. Over 35,945 frames it averaged 59.91 FPS. P50 / P90 / P95 / P99 / P99.9 / max were 16.673 / 17.159 / 17.374 / 18.128 / 28.763 / 48.961 ms. Threshold counts 44 / 19 / 0 / 0. Longest consecutive run over 25 ms seven, 16 of 596 windows below 59 FPS and at most two in succession. This is meaningful remaining hitch risk. The longest interval began at 498.45 s with 130 reported tasks and only 116 µs of lab work.

Mean main runtime 19.5%, runnable wait 0.20%, whole process 136.3%, client render activity 40.2%, sampled package peak 101 °C. Mean physics monitor 0.86 ms. Lab script 174 µs mean, 505 µs p95. Detail plus rock integration p95 / maximum 1.570 / 4.283 ms. Peaks of 5,011 total tasks, 118 on main and seven workers. Of 4,748 detail jobs, nine cancellations were counted. Maximum worker dispatch wait 1.135 ms, maximum completion to integration wait 2.016 s and request to completion latency 3.45 s including setup. Decorative lag merits further work. See [residence and cleanup](RESOURCE_LIFETIME.md).

All 3,188 raw misses occurred on 16 m grid lines. Exact retries recovered 584 and independent capsule casts hit 589. All 2,599 remaining capsule misses were in nearest plan cells marked sea. Zero unmeshed centers or unresolved mapped land sweeps. A broad capsule can hit neighboring geometry. No missing ray was turned into gameplay authorization. The test ray reaches only 18 m below its reference. These observations do not validate deep seabed support.

## Final backend and timer checks

After the 30- and 10-minute runs, the same AC balanced 15 s harbor trial at 100% scale delivered 109.06 FPS, p95 10.770 ms for native Wayland (actual 3040 × 1710) and 246.05 FPS, p95 5.348 ms for XWayland (actual 1600 × 900). Both requested 1600 × 900 and used the Intel Compatibility path. The KDE scaling difference prevents attributing the gap to the window backend.

The separate final G50 timer trial, 20 s off on AC at 1600 × 900, measured 204.27 FPS, p95 6.365 ms, 1.481 ms mean viewport render CPU and 4.533 ms viewport GPU. Average DRM activity 93.9% is about 4.60 ms per frame. Timing was off during the principal pairs. Treat these as corroborating observations with different instrumentation.

## Run on the Zenbook or another development host

Run from the checkout root with the verified extension and the standard Linux executable at `.tools/godot` or an absolute `GODOT` path. Keep one graphical process at a time. Preserve the same power source, firmware profile, panel, desktop scale, renderer, resolution, render scale and synchronization when comparing software. Report unmatched conditions separately. Use temporary test launchers only, never substitute a personal data directory.

```sh
./run.sh --version
./test.sh
./test.sh --graphics
./test-lab.sh
./test-lab.sh --graphics
./production.sh test
./production.sh graphics
./islands.sh verify --headless
./islands.sh restart
./tests/character.sh
./tests/details.sh test --headless
./run.sh --headless -s tests/rock_forms.gd
./tests/rocks.sh --headless
TAG=-c3 ./tests/rocks.sh --disable-vsync
./tests/world/contact.sh --headless
./tests/world/contact.sh --disable-vsync --resolution 1600x900
COLD_EDIT=1 ./tests/world/contact.sh --headless
ROCK_SITES=1 ./tests/world/contact.sh --headless
mkdir -p benchmarks/world
TRAVEL=1 ./tests/world/contact.sh --headless >benchmarks/world/forward.log
python3 tests/world/travel.py benchmarks/world/forward.log
./run.sh --headless -s tests/world/claims.gd
./run.sh --headless -s tests/world/field.gd -- candidate
sha256sum benchmarks/world/candidate.bin
./run.sh --headless -s tests/rock_probe.gd -- 845305 845310 158 845306 845643 845571
./run.sh --headless -s tests/world/field_cost.gd
```

For a field change, first generate a separate reference on the unchanged checkout. Follow the [byte comparison](GENERATOR_PERFORMANCE.md) including `cmp`. On Linux, prefix individual synchronous graph probes with `taskset -c 0` to repeat on logical processor 0 if available. Record the core and repeat controls. Do not apply that affinity to graphical tests.

```sh
python3 tests/world/lab.py test
python3 tests/world/compare.py --pacing
python3 tests/world/lab.py G checkpoint=60 timing=1 --off --seconds 20
python3 tests/world/lab.py A --wayland --off --seconds 15
./benchmark.sh gl_compatibility
for case in B C D E F H
do
    python3 tests/world/lab.py "$case" --off --capture --seconds 15 || exit 1
done
python3 tests/world/lab.py B shadows=0 --off
python3 tests/world/lab.py F lights=0 --off
python3 tests/world/lab.py C crops=100000 buildings=150 --off --capture
python3 tests/world/lab.py render --off
python3 tests/world/lab.py gallery --off --capture >benchmarks/world/pairs.txt
python3 tests/world/gallery.py "$(head -1 benchmarks/world/pairs.txt)"
python3 tests/world/lab.py retention --cycles 30 --seconds 2 --off >benchmarks/world/visits.txt
visits=$(head -1 benchmarks/world/visits.txt)
python3 tests/world/retention.py "$visits" >benchmarks/world/residence.csv
python3 tests/world/compare.py "$visits"
./tests/details.sh profile
./tests/details.sh gallery
./tests/details.sh motion
ROCKS=1 TAG=-c3 ./tests/details.sh traversal
python3 tests/world/lab.py explore --seconds 600 --capture
```

The standard details gallery and motion scripts refresh selected material under docs/details. Use a disposable checkout with imported resources when preserving earlier boards. The 30-minute traversal writes a `PACING` JSON line and a power CSV. The 10-minute survey covers a different area using the developer camera. The forward stress run here overlapped the final retention run and more headless checks. To examine low-contention readiness, run it alone as shown.

For a cold-cache pair, use one new private directory for both cache variables and reuse it on the second pass. This leaves the desktop's caches alone.

```sh
(
    cache=$(mktemp -d) || exit 1
    trap 'rm -rf -- "$cache"' EXIT
    for pass in cold warm
    do
        XDG_CACHE_HOME="$cache" MESA_SHADER_CACHE_DIR="$cache" python3 tests/world/lab.py A --off --seconds 15 || exit 1
    done
)
```

`compare.py` without arguments runs A twice, G50 sync and G80 off. The pacing option adds G50 off. Standard output lists human-readable results and a JSON path. For existing A–H, retention or exploration JSONL files, pass their quoted paths to `python3 tests/world/compare.py` or `python3 tests/world/summary.py` for comparison JSON or CSV respectively. Preserve the neighboring log for driver identification. The gallery tool uses Pillow for the PNG comparison. Each lab export records the exact command, configuration and host. Record the checkout separately when using dirty trees. A Git revision alone cannot identify uncommitted files.
