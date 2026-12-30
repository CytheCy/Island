# Island terrain architecture and resource estimates

This plan applies to the future island. Cedar Cove and the three [Stage 2A studies](STAGE_02A_REPORT.md) remain fixed benchmarks. See [Stage 2B](PRODUCTION_TERRAIN.md) for the implemented synthetic trial and [coordinate contract](WORLD_COORDINATES.md) for the provisional 320 m span. The budgets below are estimates for design and testing.

## Island generation

Target **5 km² of land** with natural variation of approximately **4.5–5.5 km²** across seeds. Measure the horizontal footprint of the unedited island above the reference sea level, excluding surrounding ocean. Count each XZ location once regardless of slope, caves or overhangs. The provisional **4,096 × 4,096 m** generation bounds cover 16.78 km² including water. Land occupies about 29.8% at the target, or 26.8–32.8% across the range.

* Generate an irregular coastline from the seed. Estimate area on a coarse mask, refine shoreline cells and check for a margin of open water on every side. For outliers, adjust the coastline scale deterministically and recheck. Allow different shapes and areas within the range. If long peninsulas need more space, adjust the bounds for new worlds while keeping **0.5 m** base voxels.
* Plan connected features across chunk boundaries. Use regional elevation, slope, drainage and exposure to vary the landscape, shelter secluded bays and distribute larger forests. Reserve gentler ground for agriculture and several potential settlement sites. Plan longer roads between sites and extensive walking trails through forests and along the coast. Stream detailed vegetation and path geometry locally.
* Keep regional planning cheap. For example, at 8 m spacing a 512 × 512 grid of 32-bit heights takes 1 MiB per layer. Use it for broad geography, then sample fine detail in world coordinates so chunk order cannot change the result. Keep the generator independent of the test cove.

## Technology options

The [Stage 2A comparison](VOXEL_COMPARISON.md) favors further evaluation of the pinned Godot Voxel Tools extension with VoxelLodTerrain, clipbox streaming, a signed distance field (SDF) and VoxelMesherTransvoxel. Stage 2B adopts this combination with adjustable hybrid shading. Keep seed sampling, edit records and storage contracts owned by Island.

| Concern | Voxel Tools | Custom chunk pipeline |
| --- | --- | --- |
| Streaming | Viewer-driven LOD and background work. Validate data block versus mesh block dimensions independently. | Own the priority queue, cancellation, back pressure, eviction, disk cache and neighbor lifetime. Full control over shoreline priority. |
| Surface | [Transvoxel](https://voxel-tools.readthedocs.io/en/latest/smooth_terrain/) handles transitions. Test material blending and fine shoreline steps. | Indexed marching cubes or surface nets need halo reads, consistent normals, boundary ownership, LOD transitions and extensive seam tests. |
| Editing | Use native bulk SDF operations and benchmark dirty block propagation. Check the ability to extract and restore exact edited samples. | Precise control over deltas and materials, at the cost of undo, concurrent access, invalidation and rebuild code. |
| CPU and collision | Tune [worker counts and main thread budget](https://voxel-tools.readthedocs.io/en/latest/performance/). Profile collider creation, mesh upload and destruction. | WorkerThreadPool for pure data, revision-tagged results and a bounded integration queue. Expect to profile native code for hot loops. |
| Maintenance | Pin an external dependency and test upgrades and exports. | Own all fixes, optimizations and format migrations. Consider only after identifying a measured limitation. |

## Sizing model

Use 0.5 m spacing on all axes and retain 128 m of vertical span for comparison. Actual relief and excavation depth remain open. Count 256 vertical samples per column, excluding shared borders, halos and padding. The illustrative packed format uses a signed 16-bit distance and an 8-bit material. A four-byte alternative shows sensitivity to layout.

| Dense footprint | Horizontal columns | Samples over 128 m | 3 bytes/sample | 4 bytes/sample |
| --- | ---: | ---: | ---: | ---: |
| 4.5 km² land | 18,000,000 | 4,608,000,000 | 12.87 GiB | 17.17 GiB |
| 5.0 km² land | 20,000,000 | 5,120,000,000 | 14.31 GiB | 19.07 GiB |
| 5.5 km² land | 22,000,000 | 5,632,000,000 | 15.74 GiB | 20.98 GiB |
| Entire generation square | 8,192 × 8,192 | 17,179,869,184 | 48 GiB | 64 GiB |

The land rows multiply area in m² by four columns per m². They omit seabed and partially occupied coastal chunks. The full square contains 256 × 256 × 8 = 524,288 logical 32³ chunks. Each extra 16 m of vertical span would add 65,536 such chunks, or 6 GiB at three bytes per sample. Use 64-bit arithmetic for world totals and offsets. Avoid allocating or saving either dense volume.

## Active memory budget

A logical 32³ chunk spans 16 m, matching the Stage 2A mesh block at full resolution. It covers eight native 16³ data blocks of 8 m each. The model counts 96 KiB per logical chunk at three bytes per sample, or 128 KiB at four. A one-sample halo on every side multiplies raw storage by 34³ / 32³ ≈ 1.20. Verify actual channel layout, compression and duplication on the chosen engine.

* Start with a 17 × 17 column window around the player (about 128 m radius). Three active vertical chunks per column give 867 chunks or 81.3 MiB raw at three bytes per sample (97.5 MiB with halos). Classify uniform air and solid blocks cheaply. Caves, cliffs and edits may invalidate this assumption. Allow 256 MiB CPU for active samples, halos, dirty copies and distant LODs.
* A flat crossing is roughly 32² quads, 2,048 triangles. Budget 4,000 vertices × 32 bytes plus 6,000 triangles × 12 index bytes per surface chunk, about 195 KiB. At 400 visible chunks that is 76 MiB for one copy. Reserve 256 MiB for GPU and staging meshes combined. Noisy fields can greatly exceed this estimate.
* Start with collision inside 48 m (7 × 7 columns), prioritizing the feet and predicted motion. At 49 surfaces × 6,000 triangles × 36 bytes, raw triangle data is 10.1 MiB before acceleration structures. Reserve 64 MiB. Keep old collision until replacement is ready. Test border jumps and digging underfoot.
* Reserve 128 MiB for vegetation including geometry and textures. For example, 100,000 transforms at 48 bytes plus 16 bytes of tint each use 6.1 MiB per copy. Use spatial MultiMesh batches per species and LOD, deterministic variation, short grass draw distances, simplified distant tree silhouettes and near-only shadows. Regenerate affected patches after edits.
* These budgets total 704 MiB, leaving less than 320 MiB for regional maps, indexes, queues, allocator overhead and temporary spikes. Target under 1 GiB incremental terrain memory on the shared-memory GPU including queues and temporary spikes. Measure RSS and graphics allocations separately and avoid double counting shared pages.

## Streaming and distant views

Keep the active window independent of island size and travel history. Skip open ocean where terrain is unnecessary, represent uniform air and solid regions compactly and regenerate clean chunks on demand. Stream seabed where visible or editable. Track bytes as well as chunk counts. Under pressure, defer distant work and limit prefetch before compromising nearby ground or edits.

* Prioritize collision underfoot, predicted movement and nearby edits. At 7 m/s a new 17-column strip enters every 2.29 s on an axial walk, about 22 logical chunks/s at three vertical layers. Diagonal movement, cliffs, caves and teleports can demand more.
* Generate samples and meshes in background jobs. Start trials with four workers and 2 ms per frame of main-thread integration. Bound in-flight bytes, pending uploads and dirty writes. Coalesce strokes, snapshot halos, tag work with revisions and discard stale results. Apply scene changes on the main thread. If writes fall behind, throttle new edits until space is available. Never evict an unsaved revision.
* Test 0.5, 1, 2 and 4 m sampling with transitions around 128, 256 and 512 m and hysteresis. Coarser levels are derived views. All edits and authoritative samples stay at 0.5 m. For distant headlands across bays, use simplified tiled meshes with seam transitions, coarse forest silhouettes, visibility culling and no distant collision. Cap mesh bytes and draw calls even from summits.
* Invalidate affected neighbors, coarser parents, distant meshes and vegetation patches when samples change. Rebuild from the seeded base plus persisted and pending edits. Keep small decorations such as stones and driftwood separate from voxel geometry.

## Future validation plan

1. **Stage 2B** uses a separate bounded streaming trial with the chosen style. Start with the Stage 2A 128 m request and three levels for SDF. Compare 16 and 32 cell mesh blocks. Repeat the five-minute route on clipboxes and stress reversals, diagonal travel, teleports, border jumps and digging underfoot. Check grazing and overhead views for cracks.
2. **Before full island generation**, sample many seeds using the regional plan. Record land area, coastline clearance and geographic variety. Cross-check the area estimate against finer shoreline samples. Test long views across bays, dense forests and edited cliffs in representative regions.
3. **Once storage is chosen**, traverse previously unseen regions, edit them, restart and return. Check that memory stabilizes as distance traveled grows, queues drain, clean exploration adds no permanent terrain payload and edits survive eviction at every viewing distance.

Keep the Intel 155U target of 60 FPS at 1600 × 900 Medium on Compatibility with VSync, p95 ≤16.67 ms, under 1 GiB incremental terrain memory, no missing ground and nearby edits visible within 100 ms. Record p99, memory high water, queue depth, time to first walkable surface, edit-to-mesh and edit-to-collision latency. Compare identical visible routes on battery and AC.

[Stage 2A measurements](TERRAIN_BENCHMARKS.md) show why these targets still need validation. The 256 m blocky test added an estimated 1,852 MiB of process memory. The five-minute synced runs missed p95, and the distant hybrid probes omitted dense forests and clear long sightlines. Investigate custom native meshing only if profiling identifies a specific bottleneck or unsupported edit requirement.

## Future storage contract

The [current development checkpoint](TERRAIN_SAVE_FORMAT.md) uses compressed native blocks and one ID per seed. The following is the longer-term contract.

* Each named island gets an immutable UUID directory under `user://islands/`. A rebuildable catalog maps UUIDs to display names, last played time and thumbnail. Renaming affects metadata only.
* A versioned manifest records format major/minor, world UUID, name, seed as a decimal 64-bit string, generator ID and version, parameter snapshot including actual generation bounds, sea level and coastline settings, material registry version, chunk edge, voxel spacing, coordinate convention and committed revision. Preserve old generators or offer a backed-up migration. Never silently regenerate an older base with a new algorithm.
* Store changed chunks only, keyed by signed integer XYZ at the finest level. Record encoding version, revision, payload size and checksum. Use compressed full replacement samples for dense edits and sorted local sample overrides for sparse edits. Rebuild coarse LOD, collision and vegetation caches. Page the region index on demand. At three bytes per sample, 1,000 fully replaced logical 32³ chunks cost 93.75 MiB raw and 10,000 cost 937.5 MiB. Actual disk use depends on edit density, compression, metadata and retained revisions.
* A binary little-endian player record holds three float64 world coordinates in meters, body yaw and local camera pitch and roll in radians, plus the rotation order and a record version. Preserve the controller values without decimal rounding. Store future free camera orientation as quaternion XYZW in a new version. Restore after nearby collision is ready, before accepting input. Use a recovery spawn only if the saved pose is invalid and flag it to the player.
* Write immutable revision files, flush and validate them, then atomically replace the manifest on the same filesystem. Retain the previous valid revision until recovery checks pass. Test interrupted writes, corrupt chunks, old formats, duplicate names, negative coordinates and exact pose round trips.

## Stage 3A update

The current implementation and its limits are described in [island generation](ISLAND_GENERATION.md), [planning maps](GEOGRAPHICAL_MAPS.md), [validation](ISLAND_VALIDATION.md), [diversity](ISLAND_DIVERSITY.md) and the [report](STAGE_03A_REPORT.md). Earlier sizing estimates above remain planning references.

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

The current [geographical survey](ISLAND_DIVERSITY_SURVEY.md) uses 504 v4 plans. The [report](STAGE_03D_REPORT.md) and [measurements](STAGE_03D_BENCHMARKS.md) cover full-scale streamed exploration. The planning surface and bounded caches remain independent of explored area.
