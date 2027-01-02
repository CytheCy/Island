# Resource lifetime · Stages 4C.2 and 4C.3

## Measured residence

[Endurance exports](STAGE_04C2_BENCHMARKS.md) measure the whole Godot process. Initial RSS is the pre-plan game/menu reading. First and last are five-second trace endpoints, inclusive of engine, terrain, geometry, lab populations and driver allocations. Exit is after the scene was detached and native work drained but before process termination.

| MiB or count | 30 min G | 2 h survey |
|---|---:|---:|
| Pre-plan / first / last RSS | 259.85 / 425.23 / 493.95 | 260.66 / 409.19 / 526.81 |
| Last minus pre-plan RSS | 234.10 | 266.15 |
| Exit RSS | 478.02 | 511.06 |
| Static engine memory first / last MiB | 186.95 / 253.16 | 192.03 / 287.21 |
| Sampled peak native used / pool total MiB | 12.76 / 53.74 | 37.45 / 67.17 |
| Peak mesh / data blocks | 410 / 22,232 | 478 / 22,912 |
| Peak nodes / Godot resource monitor | 286 / 65 | 272 / 65 |
| Retained rock meshes / hull sets | 248 / 65 | 330 / 110 |
| Peak sampled rock owners / cached candidate cells | 11 / 180 | 19 / 191 |
| Peak detail instances / allocated slots | 618 / 1,888 | 735 / 3,888 |
| Scene detach / full drain ms | 17.7 / 314 | 26.6 / 466 |

These samples support the incremental 1 GiB target for the tested workloads. They are not exclusive GPU accounting or proof of a bound on every dirty world. The resource monitor does not enumerate native rendering or physics RIDs. Shape sets may contain multiple convex resources. Active owners are actual layer-three shapes grouped by rock. The engine exposes no complete count of attached terrain shapes. A meshed block may have no solid surface.

Survey RSS at 0 / 20 / 40 / 60 / 80 / 100 / 120 minutes was 409 / 488 / 493 / 510 / 512 / 524 / 527 MiB. The rock library hit all 330 meshes and 110 hull keys by minute 20. It cannot explain all later growth. Engine static memory changed from 287.10 to 287.21 MiB over the final 20 minutes. G grew about 69 MiB over the repeating corridor and 1.78 MiB in the last five minutes. Retained pools, allocator high-water marks and driver caches are plausible contributors. The data do not isolate a leak or prove its absence.

## Ownership and queues

The upper bounds are per visit. Rock mesh keys span 110 forms × 3 levels. Collision uses one medium source per form, split into parts where necessary. A trimmed 15 × 15 candidate cache surrounds at most 11 × 11 rock cells. Ground details use 9 / 25 / 49 cells and at most two worker jobs. GPU batch capacity grows geometrically per variant and resets on reconfiguration or exit. Tile caches die with their job. The shared column buffer belongs to a single stream. No cache key includes elapsed time or total explored area. Synthetic route-bin tracking is test-only.

G finished 15,157 detail preparation jobs with 318 cancellations counted, survey 50,790 and 652. The largest observed worker-queue waits were 1.04 / 1.08 ms and completion-to-integration waits 497 / 1,952 ms. Maximum sampled outstanding detail age was 4.48 / 4.22 s, rock age 0.117 / 1.735 s. High visual lag remains possible, particularly during relocation, cold entry or sweeping changes of direction. The native task peak of 7,736 in the survey exceeds the historical Lenovo peak on a different workload. There is no explicit native hard job cap.

The harness verifies weak references to terrain, presentation, rock library, detail stream, fixture and simulation after exit. Native used blocks and all reported jobs must reach zero. The pool can retain unused memory for later visits. The lab checks are separate from the native SQLite checkpoint tests and cannot validate a future population database. See [future budgets](MEMORY_BUDGETS.md).

## Re-entry and edit checks

The graphical v4 `./islands.sh repeat --disable-vsync` series completed 20 distinct visits, saving and immediately restoring each world. Restore RSS went from 395 MiB at the first switch to 456 MiB at the last. The exit reading was 408 MiB with zero used native blocks. The short v5 three-island pilot also released the checked visit resources. Its initial survey placement crossed the island too quickly for immediate camera support. The timed two-hour route therefore waits for local meshing and the initial queue to drain before measurement. Real walkers keep their production relocation gate throughout.

The 45-cut synthetic fixture and multi-version separate-process restart checks complement the repeated routes. Sparse terrain changes, water suppressions and bounded undo history are real. The long G/survey round trips serialize only disposable lab state. No conclusion about hours of continuously dirty native checkpoints follows from the long timings.

## Stage 4C.3 re-entry series

On the 155U, AC, tuned balanced, XWayland at 1600 × 900, Medium 100%, Compatibility, one uncapped process completed 30 graphical entries and exits. The [reproduction commands](STAGE_04C3_BENCHMARKS.md) produce JSONL and a [snapshot CSV](../tests/world/retention.py). Here the input was `retention-1798852565877667897.jsonl`. The headless forward test and additional correctness checks overlapped some visits. An earlier series ended after 26 exits. A complete pilot predated the final landing correction. Both are excluded here.

Sequence 158, 155, 845305, 845306, 845310, 845530, 845571, 845643, 845626 and 723520 repeated three times. Rebuild each regional plan. The first pass digs under the landing and saves. The next two restore the same private checkpoint for each seed and check the cavity. Switch Low → High → Medium on every visit while checking player position and physical rock owner count at Apply. Visit the summit and return on every fifth cycle starting with the first. Measure settled after landing, streaming and detail queues drain, before instantiating the synthetic population. Run a short 80 km/h survey, exit, drain native tasks, verify weak references including the plan, then measure the empty menu. No landing retries.

| Snapshot, MiB | Visit 1 | Visit 10 | Visit 20 | Visit 30 |
|---|---:|---:|---:|---:|
| Settled RSS | 411.88 | 455.65 | 456.43 | 457.04 |
| Settled Godot static | 181.12 | 180.13 | 180.52 | 180.83 |
| Exit RSS | 395.87 | 423.77 | 424.56 | 425.17 |
| Exit anonymous | 259.26 | 287.17 | 287.95 | 288.56 |
| Exit file backed | 136.59 | 136.59 | 136.59 | 136.59 |
| Exit Godot static | 111.51 | 112.02 | 112.38 | 112.67 |
| Exit native standard current | 10.37 | 10.58 | 10.94 | 11.23 |
| Exit native voxel capacity | 11.81 | 11.99 | 11.99 | 11.99 |
| Exit native voxel used | 0 | 0 | 0 | 0 |

Initial pre-plan RSS 258.15 MiB. Settled RSS increased 198.97 MiB at the highest snapshot. Exit RSS rose 1.40 MiB from visit 10 to 30, including 0.61 MiB during the last ten. Cohort means of exit RSS were 422.90, 427.40 and 428.07 MiB. There was an earlier transient empty reading as high as 456.75 MiB. Exit Godot static rose only 0.29 MiB over the final ten visits. No sampled swap. Every exit showed 337 menu nodes, 2,653 objects, 66 monitored resources, no used voxel blocks and zero reported native tasks. Median detach was 21.30 ms and median time including drain 72.18 ms, maximum 675.27 ms. Detach is part of transition work.

### Interpretation

The measurements support an approach to a warm plateau for this workload, with a small remaining upward drift. They cannot identify every owner of retained anonymous memory. The pool reserves about 12 MiB even when empty. File-backed pages barely move. The static monitor and voxel reservation changes do not account for all of the anonymous RSS increase. Reusable allocator arenas and Mesa, shader and physics allocations remain plausible. Neither the Linux shared mapping field nor Godot resource count measures unified GPU residency. The cold-cache A launch also had a much higher peak than the warm launch, without a way to assign it solely to shaders.

The fixture checked release of the plan, terrain, presentation, rock library, detail stream, proxies and simulation. Short-visit traces reached 65 rock meshes, eight cached hull sets, four active owners and 1,555 decorative instances. Their visit owners did not accumulate. This supports keeping the bounded caches and existing cancel, join and release paths. No forced allocator trim, driver flush, cache purge or custom allocator was introduced. Compare long-run trends, including active owners and static memory, before attributing a leak. Reopen profiling if later cohorts show reproducible continuing growth, unreleased owners, persistent tasks, swap or erosion of the [terrain budget](MEMORY_BUDGETS.md). Retain desktop headroom and account for shared graphics once.

## Final traversal and exploration

The 30-minute controller and aerial route had a pre-plan baseline of 258.39 MiB. Timing began on the climbing route at 406.54 MiB. The process ended measurement at 488.97 MiB and the post-cleanup reading was 473.05 MiB. RSS grew only 0.06 MiB over the final five minutes, an aerial phase with fewer near objects. The maximum sampled increment over pre-plan was about 231 MiB. The per-frame queue peak of 20,530 is separate from the ten-second trace maxima. The native pool reached 53.74 MiB capacity and 10.96 MiB used in traces. Both jobs and used blocks drained to zero.

| Minute | 0 | 5 | 10 | 15 | 20 | 25 | 30 |
|---|---:|---:|---:|---:|---:|---:|---:|
| RSS MiB | 406.54 | 446.34 | 472.78 | 483.87 | 485.02 | 488.91 | 488.97 |
| Godot static MiB | 181.94 | 212.43 | 250.06 | 259.28 | 252.78 | 245.05 | 245.52 |
| Voxel capacity MiB | 12.15 | 30.10 | 53.16 | 53.67 | 53.74 | 53.74 | 53.74 |

Ground work integrated for 49.24 s cumulatively, with a 4.01 ms single-frame peak. Boulder placement used 6.83 s with a 3.91 ms peak. Average costs over the full interval were about 0.46 and 0.06 ms per frame, including pre-measurement setup in the counters. Expensive individual creations can still exceed the desired integration allowance.

A separate ten-minute survey at 80 km/h through 156 route bins used `explore-1798856494305239318.jsonl`. Pre-plan 259.93 MiB. At 0 / 2 / 4 / 6 / 8 / 10 minutes RSS was 413.40 / 453.04 / 466.05 / 466.76 / 468.56 / 473.51 MiB. Static memory grew from 186.06 to 232.11 MiB. Rock meshes went from 8 to 326 and hull sets from 0 to 107. The process still grew by about 5 MiB in the final two minutes as the library approached capacity. This shorter exploration alone does not establish a plateau. Peak sampled active owners 12, detail instances 430, mesh blocks 458, data blocks 21,644, voxel used 6.30 MiB and capacity 39.74 MiB. Scene detach took 18.93 ms and drain 370.44 ms. Exit RSS 457.71 MiB, no native work or active voxel bytes. Savings from forcing pool destruction would be limited by that capacity, while the cost of replacing it on the next entry is unmeasured.

These whole-process increments of approximately 199, 231 and 214 MiB are well inside the incremental 1 GiB terrain target for these scenarios. The simple gap at the highest observed increment is about 793 MiB. This is neither a per-owner accounting nor a safe allocation for additional content. Continue checking integrated graphics residency, edits, driver caches and unrelated desktop load.
