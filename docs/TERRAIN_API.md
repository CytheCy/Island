# Terrain interface

Use the active production node on the main thread. All public placement and brush coordinates are meters.

* `queries.point(Vector3, original = false)` returns solid occupancy, dominant material, modified status, signed height above sea level and native SDF. A negative value is solid. The implicit field is only approximately metric. A point addresses the floored sample. Modified compares stored distance and packed materials to generation at this sample.
* `queries.elevation(Vector2(x,z), original = false)` finds the highest air/solid crossing with vertical interpolation. `queries.surface(...)` adds elevation, upward height-field normal, slope in radians, placeable and vegetation flags to the supporting sample. Modified includes a change of height. Placement means above sea level on solid terrain below 0.35 radians. Use point probes inside caves. These tests cannot establish whole-footprint stability.
* Out-of-range or unavailable data yields an empty dictionary or NaN. Original always runs the generator. Current reads live LOD0 when editable, otherwise one SQLite block at a time with generator fallback. Wait for eviction writes before remote reads. Vertical scans are synchronous and intended for sparse probes. Batch or cache regional summaries before large placement passes.
* `editor.apply(operation, center, radius, material = 1)` submits dig, add, paint, level or smooth. Radius spans 0.75–3 m. Overlap dig spheres for tunnels. Level cuts and fills a box snapped to the sample grid. Smooth uses a native radius-one blur. Paint uses packed material weights. `editor.history(redo = false)` swaps native channel snapshots for up to 16 strokes. History is session-local.
* A false result means invalid parameters, unavailable region, active save or a potentially unsafe fill. Retry after remeshing or moving away. A true result means submitted. The native tool invalidates neighboring meshes, colliders and LODs asynchronously. `editor.changed(region: AABB)` is an immediate conservative invalidation in meters. Recheck supports and defer physics placement until remeshing completes. F3's ray change measures the first displaced hit or miss. −1 means unavailable. Color-only edits need no displacement.
* `relocate(Vector3)` requests a safe move. Wait for the game's loading flag to clear. `await terrain.save()` commits an explicit checkpoint. Use `game.production(world, true)` to rebuild the scene from it.

Registry IDs are permanent. Air 0, grass-covered soil 1, topsoil 2, subsoil 3, clay 4, sand 5, gravel 6, weathered rock 7, solid rock 8 and bedrock 9. Materials.properties returns name, color, hardness, vegetation and excavation hints. Developer tools can override gameplay hints. The shader uses the same palette and interpolated weights. Hybrid reduces face-normal influence on steep faces and uses a less aggressive simplifier than the Lab. Set facets to zero before setup for smooth terrain.

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

On v4 plans, [regional queries](REGIONAL_GEOGRAPHY.md) add hardness and access and refine agriculture and settlement. Use [placement screens](PLACEMENT_SUITABILITY.md) for route and connected terrace records. Current terrain and water queries still take precedence after edits.
