# Stage 4C.3 · Terrain performance and travel safety

## What changed

The main correctness finding was the interval between a surface appearing and physics or the destination of a cascading edit being ready. A fine mesh alone cannot authorize a write or a landing.

* [Editor](../production/editor.gd) checks every affected coarser destination before recording history, painting, changing geometry or restoring an undo snapshot. A large viewer jump starts a short settling check. A normal landing already supplies the quiet barrier. A rejected attempt consumes no history.
* [Landing](../production/terrain.gd) now waits for six distinct quiet physics ticks on procedural terrain. A missing center hit keeps rock selection and the saved pose pending for up to 30 more ticks. The search, recovery, watchdog and existing movement restrictions still apply. No support geometry is invented.
* [Readiness](TRAVEL_SAFETY.md) distinguishes supported terrain, obstacles, gaps, water, pending data, pending collision and uncertainty. It tests overlapping footprints and sweeps for clearance. The [experiment](PREDICTIVE_STREAMING.md) can bias one native viewer with a capped, rate-limited lead. The physical subject retains its own rock activation center. The bias stays in the disposable lab.
* [Boulder placement](FRAME_PACING.md) now reads the exact plan fields it uses. Random draws, competition and contact criteria are unchanged. All candidate records agreed over 3,711 cells. The detailed Salish shader reuses 13 constant pigments while keeping the editable profile texture.
* [Settings](GRAPHICS_SCALABILITY.md) allow independent Salish material and decoration choices with preset inheritance. Existing configurations inherit by default. Low, Medium and High remain functional. No automatic quality reduction, separate Performance preset or empty Ultra tier.
* F3 retains the existing metrics. **Shift + F3** toggles an optional heading-up corridor in production terrain. It shows sampled columns, the verified prefix, stop, speed, estimated terrain limit, waiting work, recent p95 and viewport timing. F3 closes both. Leave expanded diagnostics off when timing. The probes can be expensive.

The 0.5 m lattice, six island LODs, Transvoxel, 4,096 m square domain, land area target of roughly 4.5–5.5 km², Medium sight lines, shore, freshwater, geology and mainland art are unchanged. No new runtime dependency, renderer, geographic version or save format. Cedar Cove and the isolated Terrain Lab remain separate. All test writes used disposable data.

## Measured on the target

ASUS Zenbook S 13 UX5304MA, Core Ultra 7 155U, Intel MTL integrated graphics, about 30 GiB shared RAM. Fedora 45 KDE Wayland, Mesa 26.3.2, Godot 4.8 stable standard Linux x86-64 with the pinned Voxel Tools extension. The final matched pair below ran on AC, balanced, XWayland, Compatibility, 1600 × 900, Medium, 100% render scale. It compares the incoming 4C.2 working files and the corrected code on the same machine. [All percentiles, tails, worker queues, temperature, native Wayland and earlier battery comparisons](STAGE_04C3_BENCHMARKS.md).

| Matched workload | 4C.2 | 4C.3 |
|---|---:|---:|
| Harbor uncapped first / return FPS | 235.96 / 232.69 | 252.49 / 249.75 |
| G50 synchronized FPS | 59.97 | 59.99 |
| G50 synchronized p95 / p99 ms | 17.359 / 17.794 | 17.252 / 17.722 |
| G50 synchronized frames >25 / >33 ms | 2 / 1 | 1 / 0 |
| G50 detail plus rock integration p95 ms | 1.618 | 1.208 |
| G50 cumulative boulder work ms | 561 | 308 |
| G50 boulder selection component ms | 401 | 179 |
| G50 uncapped FPS / p95 ms | 203.25 / 6.389 | 210.24 / 6.357 |
| G50 uncapped p99 ms | 8.120 | 8.712 |
| G80 uncapped FPS / p95 ms | 211.19 / 6.346 | 230.04 / 5.791 |

G50 and G80 use the same Village route at 50 and 80 km/h with artificial background work. The camera can cross unverified ground. No complete one-second window fell below 59 FPS in the final synchronized 90 s pass. The longest synchronized interval was 28.64 ms near the start. The longest uncapped one spanned a lab checkpoint. Higher G50 uncapped p99 remains a regression in this pair. One run cannot establish a stable difference in the tail.

**Uninterrupted 30-minute traversal.** 107,853 frames, 59.92 FPS, p50 16.66, p90 17.56, p95 17.98, p99 18.88, p99.9 28.30 and maximum 42.73 ms. There were 128 intervals over 25 ms, 47 over 33 and none over 50 or 100. The longest sequence over 25 ms was three. Of 1,786 complete windows, 37 dipped below 59 FPS, at most three in succession. The route included 8.42 km of ground travel, walking, sprinting, climbing, a successful jump onto a rock, digging, undo, redo, repeated transfers and a final six-minute aerial phase. No missing support, unmeshed or below-ground observation occurred in 946 off-floor physics samples outside loading. Transfer windows included the two longest intervals. [Phase and queue breakdown](STAGE_04C3_BENCHMARKS.md#final-endurance-and-graphical-checks).

Synchronized G50 consumed about 3.01 ms of scheduled main CPU time per frame and about 7.78 ms equivalent client render-engine activity. Mean physics monitor time was 0.94 ms. A separate final uncapped pass measured 1.48 ms viewport render CPU and 4.53 ms viewport GPU. The GPU can run at different clocks under synchronization. Compositor waits, scan-out, native attachment and uploads cannot be apportioned individually. A synchronized p95 above 16.67 ms coexists with much shorter uncapped work. Preserve the pacing goal.

**Engineering estimate.** Against the [proposed subtotals](PERFORMANCE_BUDGETS.md) and the final synchronized averages, about 9.5 ms main and 5.5 ms render activity remain before the respective reserves. They overlap. The earlier battery comparison gave 7.4 and 5.6 ms. These are screening values. Test small increments against actual busy frames, representative animation, path queries, lighting and uploads.

## Travel envelope

| First band, samples | Highest tested speed with every station covered, centered / predictive | Failed wheel stations at 80 km/h, centered / predictive |
|---|---:|---:|
| 64, ordinary | 50 / 50 km/h | 5,016 / 21,231 |
| 96 | 65 / 65 km/h | 1,299 / 160 |
| 128 | 80 / 80 km/h | 0 / 0 |

Each 80 km/h configuration tested 48,000 wheel stations against a 48.93 m level stop. [All nine speed rows](STAGE_04C3_BENCHMARKS.md#forward-readiness) separate gate and post-gate misses. No immediate wheel station was lost. The widest band already covered the test with zero lead at 80 and almost twice the ordinary data blocks. None covered 100. Keep the centered production viewer. The 96 result merits further study with sustained directions and limits on sudden changes.

The separate clearance sweep passed the assumed stop through 65 km/h along one mostly level line. A downhill section invalidated the 80 km/h stopping assumption even though every station on that line had support. Legitimate obstacles shortened other probes to almost zero. **No general continuous vehicle speed is certified.** Future movement should withhold acceleration or brake early enough to stop within a fresh verified prefix, reserving time until the next check. Use a real swept chassis, steering, suspension, grade, obstacle range and tested braking before enabling vehicles. No vehicle controller was added.

## Visual review and physical identity

[Ground and coast](headroom/coast.jpg) · [Freshwater](headroom/water.jpg) · [Rock, summit, excavation and overview](headroom/land.jpg). Control on the left, updated shader on the right. Across 13 views the equal-weight mean of per-view frame medians went from 6.105 to 5.404 ms. Eleven were faster on AC. Near and Creek were slower with high within-mode variation. Seven static pairs had zero RGB difference. The others showed mainly water animation. The rock face had mean error 0.00003 on a 0–255 scale. No visible loss of walking-height detail, geological definition or atmospheric fade emerged in this inspection.

The [field test](GENERATOR_PERFORMANCE.md) compared 2,483 buffers, 111,080,634 bytes, with zero differences. Separate-process save and restart passed versions 1–5, including edited data and precise pose. V5 cliff generation remains 1.73 times v4 on six pinned probes. Removing images or noise changes output. Keep the current graph. Any native change requires a separate decision and full equivalence suite.

## Lifetime and scalability

The final [30-visit series](RESOURCE_LIFETIME.md) comprised ten distinct plans and two rounds of returns to edited checkpoints. After exits 10, 20 and 30 RSS measured 423.77, 424.56 and 425.17 MiB. All checked owners released. Native tasks and used blocks reached zero on each exit. The unused voxel pool retained 11.99 MiB. Standard native and anonymous usage drifted slightly. The observations support a warm plateau with residual uncertainty about allocator and driver ownership. There is no evidence here to justify forcing expensive cache destruction.

The [population fixture](STAGE_04C3_BENCHMARKS.md#artificial-load) exercised the requested planning counts through regional densities, mobile and household records, nearby geometry and simplified updates. The planning mix measured 227.28 FPS in its development run. Four local lights including one shadow raised a room proxy's p95 from 6.02 to 12.37 ms. Remote record updates and 150 repeated shells omit real schedules, skinning complexity, interaction, visibility and navigation. No population ceiling follows. Retain world-scoped IDs, local activation, shared time, independent interiors and event-driven distant activity in the [roadmap](LONG_TERM_ROADMAP.md).

The 30-minute run added about 231 MiB above the pre-plan RSS. The additional ten-minute 80 km/h survey averaged 59.91 FPS and 17.37 ms p95. It reached 473.51 MiB RSS and exited the scene at 457.71 MiB with all reported native jobs and used blocks cleared. All 2,599 unconfirmed sweeps were over mapped sea. The probe range does not establish the condition of the seabed. Keep incremental terrain under 1 GiB. The 5 GiB whole-game allocation is provisional. Measure integrated graphics sharing, desktop needs, driver residency and loader peaks before increasing it. The Zenbook is the minimum intended gaming machine. The Lenovo 81CT remains useful for development and relative testing, with no frame-rate requirement or memory ceiling for the finished game. Leave room on dedicated graphics for richer forests, longer decorative ranges, water and lighting.

## Decision for Stage 4D

**Proceed with environmental art.** The replay, restore, visual and long-route results justify moving forward while continuing to measure the terrain foundation. Stage 4D has not started.

| Class | Remaining work |
|---|---|
| A · Correctness and data | No known unresolved critical failure in the tested paths. Retain the cold landing, rejected brush, delayed collider, rock revisit, raw field and independent restart checks. Any reproducible lost edit, altered pose, physical mismatch or unsupported release blocks further integration. |
| B · Performance alongside art | Keep testing synchronized tails, first-use uploads, transfer spikes and the G50 uncapped p99 regression. The 10-minute camera run included a sequence of seven intervals above 25 ms. Detail publication waits can reach seconds. Track waiting work and full-cost frames as new surfaces arrive. |
| C · Transportation | Direction reversals exposed demand lag. The 20 m rock ring cannot certify distant braking clearance. Revalidate obstacles, curves, grade, support lifetime and braking with actual vehicles. Budget or incrementally reuse expensive clearance probes. |
| D · Scalability | Revisit occupied interiors, lights, alpha coverage, navigation, distant scheduling, driver residency, dirty worlds and dedicated GPU quality with representative content. Evaluate the proposed native profiling work separately. |

**Repeat on the Zenbook** with `python3 tests/world/compare.py --pacing`, `./tests/world/contact.sh --headless` and `TRAVEL=1 ./tests/world/contact.sh --headless`. For endurance use `ROCKS=1 TAG=-c3 ./tests/details.sh traversal`, then `python3 tests/world/lab.py explore --seconds 600 --capture`. The [complete command sequence](STAGE_04C3_BENCHMARKS.md#run-on-the-zenbook-or-another-development-host) includes cross-host reporting, isolated cache tests, paired screenshots and retention exports. See [failures and retests](STAGE_04C3_BENCHMARKS.md#regression-and-run-history) for the issues found during development.
