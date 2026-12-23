# Terrain memory

On the Intel 155U shared-memory system, the 30-minute synced XWayland run used 248.6 MiB of process RSS before launch. Cedar Cove was detached and retained. Linux VmHWM ended at 311.6 MiB, an estimated **63.0 MiB incremental**. This includes driver, allocator, trace and scene costs. The largest short throughput increase was 148.3 MiB at 64 m on the first run. Cold initialization and native pool variation complicate comparisons.

| Minutes | 0 | 5 | 10 | 15 | 20 | 25 | 30 |
|---|---:|---:|---:|---:|---:|---:|---:|
| RSS MiB | 306.1 | 307.2 | 308.8 | 309.0 | 310.4 | 310.6 | 311.6 |

The 181 ten-second snapshots during 22.28 km of travel show 6,322–8,704 data blocks and 61–174 mesh blocks. Only five snapshots had pending tasks. Per-frame polling saw up to 4,183 summed tasks. The queue was empty at the final trace. There was no proportional increase in resident block count with distance. **RSS grew 5.5 MiB** during sampling. The harness retains all frame intervals for percentiles. Allocator retention and a small leak cannot be distinguished from this run. Repeat with a constant-size timing histogram, dense edits and multi-hour routes.

| Allocation | Planning MiB | Measurement or gap |
|---|---:|---|
| Active samples and LOD | 256 | Native voxel pool 16.76 MiB allocated, 0–9.65 in use at trace times. Uncached blocks can be placeholders |
| Mesh and staging | 256 | Godot reported 39.4–46.4 MiB total video memory at trace times. Includes other resources. Mesh-only and upload peaks unavailable |
| Collision | 64 | LOD0 only. No separate byte counter |
| Future vegetation | 128 | Absent |
| Remaining | 320 | Job memory unavailable. Native standard allocator current 7.41–7.66 MiB at trace times |

The first four allowances total 704 MiB. Do not add the observed counters to RSS. GPU mappings, native allocations and pool usage can overlap. The incremental RSS estimate stayed below 1 GiB. It cannot certify the component budgets.

The viewer limits residency. Native SQLite key caching is disabled, its write cache flush threshold is 64 blocks, and undo plus redo holds at most 16 bounded local snapshots. A scene switch drops all three channel histories and the volume. Integration checks verify freed nodes, empty worker queues and zero voxel pool bytes in use. Allocated capacity can remain high. Save files, work copies and the two published slots use disk space proportional to modified terrain. There is no stress result for very large modified databases.
