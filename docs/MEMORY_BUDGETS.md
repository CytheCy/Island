# Resident memory envelopes

Provisional **MiB** including unique shared graphics pages. These are owner ceilings for a completed visit, not observed allocation totals. [Measurements](STAGE_04C1_BENCHMARKS.md) cover a much smaller asset set.

| Medium owner | MiB | Accounting boundary |
|---|---:|---|
| Engine and core | 384 | Engine, UI, retained scene, baseline render targets |
| Terrain samples | 256 | SDF, halos, map inputs, dirty blocks |
| Terrain meshes | 256 | Resident mesh and upload staging |
| Collision | 64 | Terrain and active local shapes |
| Geology | 64 | Rock meshes, placements and libraries |
| Ground details | 64 | Batch slots, contact caches |
| Vegetation | 384 | Tree, plant, crop meshes and instances |
| Building exteriors | 384 | Shared structural kits and shell batches |
| Interiors | 256 | Room, furniture and fixture geometry |
| Textures and materials | 768 | Shared atlases, masks, lighting and shadow resources |
| Characters and animals | 192 | Models, modular equipment and skins |
| Animation | 128 | Clips, poses and blending |
| Vehicles and robots | 128 | Models and local assemblies |
| Navigation | 128 | Regional, lane, local and route caches |
| Persistent records | 128 | Packed state, relationships, indexes and events |
| Audio | 128 | Decoded active voices and streaming buffers |
| Background jobs | 192 | In-flight snapshots and results |
| Temporary | 192 | Peak loading and save scratch |
| Resource cache | 256 | Idle reusable resources only |
| Safety reserve | 768 | Allocator retention and unclassified peaks |
| **Total** | **5120** | **5 GiB** |

Keep the existing incremental terrain ceiling below 1024 MiB. Samples, mesh, collision, geology and details allow 704 MiB, leaving under 320 MiB of that sublimit for their share of maps, textures, queues and transients. Charge each allocation once. Count a shared texture in the atlas pool and a cached mesh either active or idle. Use RSS, proportional mappings, Godot static and renderer counters, native used versus reserved pool and driver residency as overlapping views. RSS plus reported graphics bytes is invalid on unified memory.

The 5 GiB proposal is a starting allocation. The Zenbook has approximately 30 GiB of shared system RAM. Revisit the total after measuring physical residency including graphics under representative desktop pressure. Trial a 7 GiB High working set if it improves measured quality or reduces misses. Reserve operating system and application headroom, avoid sustained swap and track driver residency separately. The Lenovo development host does not set the total-game budget. Neither this proposal nor its reserve relaxes the incremental terrain target.

The lab enforces configurable process RSS and population bounds. Production should track owner high water, evict cold clean entries, stop prefetch, defer uploads and flush dirty data before reclaiming. Monitor post-warm slopes and exits over new seeds, heavy edits, repeated loads and long travel. A retained pool with zero active bytes is different from a growing live set.
