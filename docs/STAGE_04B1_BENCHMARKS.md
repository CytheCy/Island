# Stage 4B.1 measurements

## Test machine and method

On December 30, 2026 the available host identified itself as the Zenbook, Fedora 45 KDE Plasma Wayland, kernel 7.3.11-300.fc45.x86_64, Intel Core Ultra 7 155U (12 cores, 14 logical CPUs), integrated Intel Graphics MTL, 30 GiB shared memory with 24 GiB initially available. Mesa 26.3.2 reports direct OpenGL 4.6 and Intel Vulkan 1.4. The internal panel runs at 2880 × 1800, 60 Hz, 190% desktop scale. The launchers used Godot 4.8.stable.official.6b1d9928d, pinned Voxel Tools 1.7x and Compatibility via XWayland. This is the reference hardware. No second dedicated computer was identified.

Seed 158, 72° FOV, full render scale, Medium terrain materials and the ordinary 1,024 m viewer. Each sweep uses the same Close, Shore, Creek, Summit and Cliff camera loops. Each site contributes 50 warm frames then 240 measured intervals per setting. Decoration preparation drains before measurement. The moving traversal below includes streaming costs. FPS counts engine frames per elapsed monotonic second. Percentiles are nearest-rank process intervals including scheduling, CPU and presentation. They do not isolate GPU time or represent unique displayed images.

The pre-change 4B sweep ran on Balanced with AC connected. The subsequent profiles started after the machine resumed on Balanced battery power. Use the interleaved disabled column on the same power source for retention. The earlier values document the original checkout. They are unsuitable as a direct power-mismatched speed comparison.

| Pre-change 4B, 1600 × 900 | FPS | P50 ms | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|
| Uncapped | 232.70 | 4.112 | 5.949 | 6.268 | 7.866 |
| VSync | 59.99 | 16.671 | 17.428 | 17.783 | 18.450 |

## Matched profiles

| Resolution / VSync | Decoration | FPS | P50 ms | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|---:|
| 1600 × 900 off | Disabled | 207.09 | 4.436 | 7.642 | 8.509 | 104.350 |
| 1600 × 900 off | Low | 202.74 | 4.369 | 8.593 | 9.160 | 10.404 |
| 1600 × 900 off | Medium | 187.02 | 4.752 | 9.020 | 9.716 | 10.784 |
| 1600 × 900 off | High | 153.63 | 5.834 | 10.135 | 11.691 | 12.201 |
| 1600 × 900 on | Disabled | 59.70 | 16.641 | 17.649 | 18.105 | 115.872 |
| 1600 × 900 on | Low | 59.99 | 16.662 | 17.643 | 18.039 | 25.804 |
| 1600 × 900 on | Medium | 59.94 | 16.637 | 17.712 | 18.271 | 36.441 |
| 1600 × 900 on | High | 59.90 | 16.645 | 17.808 | 18.672 | 36.416 |
| 2880 × 1800 off | Disabled | 89.67 | 10.317 | 15.142 | 15.646 | 110.455 |
| 2880 × 1800 off | Low | 89.37 | 10.331 | 15.643 | 16.054 | 17.232 |
| 2880 × 1800 off | Medium | 88.05 | 10.154 | 15.982 | 16.538 | 17.348 |
| 2880 × 1800 off | High | 82.69 | 10.728 | 16.742 | 17.114 | 17.793 |

The off pass includes a 104.35 ms Shore interval. Retention is 90.3% including it and about 88.7% if that one interval is excluded from the comparison. This one ordered sweep clears 85% on this machine. Temperature, scheduling and compositor behavior can affect short tests.

| Uncapped 900p | Draws off | Draws Med | Primitives off | Primitives Med | Active | Estimated visible at start |
|---|---:|---:|---:|---:|---:|---:|
| Close | 92.2 | 104.2 | 213862 | 289766 | 772 | 38 |
| Shore | 143.2 | 177.6 | 261994 | 396800 | 1341 | 46 |
| Creek | 188.5 | 212.5 | 311122 | 377756 | 793 | 11 |
| Summit | 167.5 | 189.5 | 322010 | 360806 | 436 | 13 |
| Cliff | 170.2 | 182.2 | 306906 | 361038 | 1123 | 0 |

MultiMesh submission includes geometry outside the camera and beyond the vertex collapse distance. On Cliff, no Medium centers were estimated visible, yet additional primitives were still submitted. The estimate excludes occlusion and partial edge intersections. Engine totals include the entire scene, including other render passes. Quality changes here affect decoration alone.

## Density, shadows and memory

Sand, 1600 × 900 uncapped. Density and budget vary together. The 20,000 budget uses a 24 m radius. The other passes use 16 m. All use Medium geometry.

| Factor / budget | Active | Est. visible | FPS | P50 ms | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|---:|---:|
| Disabled | 0 | 0 | 253.30 | 3.927 | 4.438 | 4.815 | 6.168 |
| 1 / 2500 | 1506 | 141 | 209.91 | 4.678 | 5.902 | 6.426 | 6.853 |
| 2 / 5000 | 2917 | 286 | 184.51 | 5.352 | 6.040 | 6.254 | 6.313 |
| 4 / 10000 | 5133 | 515 | 155.11 | 6.422 | 6.978 | 7.160 | 8.363 |
| 10 / 20000 | 10332 | 547 | 112.72 | 8.878 | 9.561 | 10.124 | 10.731 |
| Medium with shadows | 1376 | 231 | 213.31 | 4.670 | 5.180 | 5.459 | 5.643 |
| Medium | 1376 | 231 | 216.13 | 4.618 | 5.045 | 5.220 | 6.151 |

With 1,376 active instances, limited shadows added 15 draws and 41,988 primitives on average. The mean cost difference was about 0.06 ms on this scene. Medium leaves casts off. High casts from selected families. Even without casts this sand view retained 85.3% of its disabled throughput, tighter than the five-site aggregate. Forced density 10 is a stress case. At saturation lower budgets can discard low-ranked instances around the camera in favor of higher-ranked ones elsewhere in a cell.

Process RSS after the 10,332-instance pass was 423,952 KiB versus 403,816 before decoration, a 19.7 MiB difference including retained pools. In the ordinary uncapped Shore comparison RSS was 417,332 KiB disabled and 419,136 at Medium, a 1.76 MiB difference. These observations and the capacity estimates are consistent with the 96 MiB goal. Neither RSS comparison isolates incremental graphics memory.

### All-in-frustum stress study

At the end of that run a fixed camera looked down on the material bench. The harness checked each added center against the frustum. Three Medium pebble variants cover a shuffled lattice, with 50 warm and 240 timed frames per population. This deliberately artificial diagnostic bypasses natural rejection, support and streaming. Counts represent centers inside the frame, without GPU occlusion queries. A single large upload would stall. Production slices the work.

| Centers | Slots | Append ms | Draws | Primitives | FPS | P50 ms | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 0.0 | 1 | 256 | 334.41 | 2.966 | 3.253 | 3.354 | 3.794 |
| 2500 | 3072 | 26.49 | 4 | 140254 | 275.32 | 3.597 | 3.921 | 4.056 | 5.160 |
| 5000 | 6144 | 28.95 | 4 | 280258 | 236.92 | 4.208 | 4.556 | 4.717 | 4.818 |
| 10000 | 12288 | 50.03 | 4 | 560254 | 174.75 | 5.718 | 6.080 | 6.345 | 6.922 |
| 20000 | 24576 | 84.46 | 4 | 1120258 | 125.41 | 7.956 | 8.379 | 8.721 | 9.806 |

## Thirty uninterrupted graphical minutes

XWayland, VSync, Medium, 1600 × 900. The wrapper ran from 11:19:33 to 11:49:41 Pacific including startup and exit. All power samples recorded Balanced on AC with a charging battery. Entry after plan generation took 1.970 s through settlement, including 486 ms for production setup. First mesh count appeared at 577 ms. Planning reported 2,601 ms and chart drawing 108 ms. Warm caches and the available desktop session apply.

| Phase | Frames | FPS | P50 ms | P95 | P99 | Max |
|---|---:|---:|---:|---:|---:|---:|
| Walk | 22,245 | 59.93 | 16.651 | 18.083 | 18.990 | 40.488 |
| Sprint | 54,128 | 59.98 | 16.659 | 18.114 | 18.981 | 34.601 |
| Ascent | 7,030 | 59.93 | 16.678 | 18.088 | 18.860 | 38.040 |
| Relocation and recovery | 2,818 | 59.92 | 16.663 | 17.927 | 19.081 | 36.961 |
| Brush and history | 119 | 59.94 | 16.641 | 18.027 | 18.705 | 18.970 |
| All ground | 86,340 | 59.96 | 16.659 | 18.099 | 18.970 | 40.488 |
| Elevated flight | 21,600 | 60.00 | 16.662 | 17.464 | 17.795 | 31.977 |
| Total | 107,940 | 59.97 | 16.660 | 17.982 | 18.843 | 40.488 |

The route covered 8.44 km. It climbed in 117.31 s, reversed 15 times and visited Creek, Pond, Wetland, Outlet, Seasonal, Spring, Bluff, Valley, Meadow, Harbor, DrySlope, Sand and Gravel. It included 756 wet frames. The terrain probe recorded zero misses, missing support or unmeshed ground. A 6.895 ms dig produced a changed collision ray after 49.61 ms. Undo and redo followed at 684.52 and 685.04 s. The three operations invalidated 21 cells in total. The final six minutes streamed from altitude.

The average was near 60 FPS. **P95 missed the 16.67 ms goal.** Of 34 intervals over 32 ms, 19 occurred during walking, nine sprinting, three in the first quarter-second of climbing and three during developer moves. Their cause cannot be attributed to decoration alone. The previous 4B long route differs in reversals, stops and power conditions.

Every ten seconds the harness sampled active records and counted centers within range and frustum. Ground samples ranged from 50 to 2,154 active, median 374.5, and from 2 to 239 estimated visible, median 21. There were up to 25 cells, 45 variant batches and two concurrent jobs. The median waiting queue was zero. Sampled draw counts were 68–241, median 159.5. Primitive counts were 167,624–460,694, median 308,431. At flight entry, 6,532 completed worker results accounted for 14.86 s summed worker time and 73.26 s of main-thread integration over 1,440 s. The peak recorded integration slice was 7.79 ms. Setup, eviction, scheduling and GPU execution are outside that slice. Elevated travel still dispatched jobs in areas without hits, reaching 15,898 results by exit.

At 0, 5, 10, 15, 20, 25 and 30 minutes process RSS in KiB was 426808, 444264, 445512, 450916, 454836, 456948 and 457216. Growth was 29.7 MiB. The maximum sampled process high-water mark was 446.5 MiB. Exit RSS was 430.6 MiB. Driver pools, terrain, retained timings and allocator state all contribute. Sampled instance buffer capacity peaked around 0.37 MiB before CPU bookkeeping and meshes. Native terrain tasks and used voxel bytes drained. This run bounds observed usage, without proving leak freedom.

## Geometry cost

Triangle totals for all three variants per family from the actual unindexed mesh arrays. An instance uses one variant.

| Family | Low | Medium | High |
|---|---:|---:|---:|
| Pebble | 88 | 168 | 204 |
| Beach stone | 88 | 168 | 204 |
| Angular stone | 64 | 108 | 136 |
| Fracture | 84 | 124 | 164 |
| Embedded rock | 52 | 76 | 100 |
| Gravel | 288 | 360 | 432 |
| Soil | 240 | 300 | 360 |
| Shell chip | 210 | 378 | 546 |
| Shell | 368 | 552 | 736 |
| Worn shell | 210 | 378 | 546 |
| Sea glass | 52 | 76 | 100 |
| Driftwood | 200 | 280 | 360 |
| Twig | 200 | 280 | 360 |
| Bark | 120 | 168 | 216 |
| Leaf | 108 | 144 | 180 |
| Needles | 192 | 192 | 192 |
| Pinecone | 210 | 273 | 294 |
| Moss | 240 | 300 | 360 |
| Organic debris | 200 | 280 | 360 |

## Repeated visits and evidence

The separate XWayland entry/exit check cycled seeds 155–174 with decoration enabled. After visits 1, 5, 10, 15 and 20 process RSS was 367600, 440532, 441972, 439656 and 437996 KiB. The final four samples show retained pools without a sustained upward trend. The previous presentation and support texture references cleared on each return. The separate restore fixture also verified release of a MultiMesh reference. These short entries exercise cancellation and exit while cells may still be pending.

The independent Cedar Cove Compatibility benchmark averaged 514.58 FPS uncapped, P50 1.89 ms, P95 2.74 ms, P99 3.04 ms at 1600 × 900 on Balanced battery. It has no physical ground stream and is separate from the island measurements.

Use the [reproduction commands](STAGE_04B1_REPORT.md) from the project root. Raw evidence is local under benchmarks/art/ in ground_cost-0-base-{off,on}.log, detail_cost-0-{off,on}.log, detail_stress-0.log, detail_native-0.log, 1800-5-b1.log and power-1800-b1.csv. The aggregate logs under benchmarks/details/ include baseline.log, profile.log, traversal.log, cycles.log, recheck.log, x11.log and wayland.log. Use the log assertions and completion markers. Earlier attempts with no completed route or a failed assertion are excluded.
