# Spatial coordination and invalidation

Use floor(position / edge) in meters east and south. Keep signed keys, a separate world and visit epoch, and explicit Y intervals or building/floor IDs for vertically overlapping interests. The existing 256 m planning address remains a map attribute.

| Edge | Cells across 4096 m | Candidate use |
|---|---:|---|
| 8 m | 512 | 16³ voxel data, plan spacing, detail and rock candidates, fine edit fan-out |
| 16 m | 256 | LOD0 32³ mesh footprint, doors, near obstacle and room indexes |
| 32 m | 128 | Freshwater tiles, vegetation batches, local navigation patches |
| 64 m | 64 | Dynamic entity bins, exterior shells and local light or audio selection |
| 128 m | 32 | Regional simulation, route portals, canopy and distant settlement clusters |

Larger cells reduce lookups but quadruple worst-case work on each doubling. Share conversion, interest and cancellation semantics. Avoid resampling all content onto one grid.

## Existing work and dependencies

* One [native viewer](TERRAIN_STREAMING.md) requests 1024 m and six levels. V5 uses 64 samples for both distances and 0.006 simplification error. Voxel Tools owns scheduling, eviction and LOD0 physics. Its public job counts give no byte quota. Preserve the walker’s next-area check and relocation gate. Global quiet checks can delay landing on unrelated work.
* [Medium detail](DECORATION_STREAMING.md) has 25 cells, 5000 slots and two workers. Integration stops after 56 candidates or a soft 1150 µs check. Per-variant arrays retain peak capacity. [Rock candidates](BOULDER_DISTRIBUTION.md) cover 121 cells plus halo. Four cells and a soft 900 µs check leave expensive first hulls indivisible. Retain the separate 20 m collision ring and 36 m maximum supported draw range. These two consumers already compete for about 2 ms before overshoot.
* Material atlases, regional masks and sky profiles belong to a visit. Water tiles use visibility and suppression, without a new voxel viewer. Do not confuse culling with eviction. [Freshwater](FRESHWATER.md) updates geometry and immersion together. The ocean enclosure test affects presentation.

## Proposed scheduler

Publish viewer, velocity, epoch, dirty bounds and ready capabilities. Consumers submit cell, cost in bytes, deadline, dependencies, generation and cancellation token. First reserve footing and committed edits, then imminent obstacles and approaches, visible near objects and occupied interiors, then predicted movement, regional simulation and distant visuals. Age waiting requests. Share a 2 ms integration deadline, check between candidates and cap uploads by bytes. Probe initial limits of two additional workers, 64 queued results and 32 MiB in flight **across** optional streams. Charge retained allocations to [owner budgets](MEMORY_BUDGETS.md). Backpressure optional work and dirty writers before eviction. Release render, collision and navigation handles on the owning thread.

Predict distance from speed times measured p99 readiness plus stopping and steering margin. At 80 km/h even one second is 22.2 m. A predictive decorative ring cannot create LOD0 collision. Slow or stop before missing support. On teleport increment epoch, drop obsolete demand, discard stale completions and wait for validated safe placement. Join outstanding tasks before freeing a visit. Avoid one viewer per NPC.

[Residency experiment](../tests/world/residency.gd) keeps 25 near-first cells, one immutable placement job and at most one integration per frame. Rapid relocation drops the old result even on return. It exercises reclamation and cancellation without changing terrain scheduling.

## Edits

[editor.changed](TERRAIN_API.md) already publishes conservative world AABBs for brushes and history. The [adapter](../tests/world/regions.gd) coalesces changes per touched cell including border contacts and default 4 m padding. It records merged bounds, operation set, material set, revision and update flags. Current signal producers can pass unknown operation and −1 material for conservative invalidation. The richer fields are exercised in isolation. Retain immediate live consumers.

Batch by tick and expand per consumer footprint, including neighboring tiles and vertical support. Paint refreshes material eligibility and planting. Excavation, fill, leveling, smoothing and undo additionally invalidate water, supports, navigation and collision. Remove unsafe instances promptly. Wait for remeshing, then recheck trees, boulders, buildings, tunnels, road grade and clearance. Mark unstable foundations for explicit resolution. Hold or reroute nearby actors. Keep removals and construction in separate dirty override tables. Rebuild only intersecting routes, rooms, banks and parent summaries. Existing water suppression cannot simulate changed watershed flow.
