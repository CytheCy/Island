# Salish v2 generation

Use Godot 4.8 stable and the pinned Voxel Tools extension. Create a fresh `island/geology.gd`, optionally set integer `coast_seed` and `geo_seed`, then call `generate(world_seed, values)` on one worker. Omitted seeds follow the world key. Values are empty or 16 numbers in [0,1] with −1 for automatic. The first seven follow [the coast contract](ISLAND_GENERATION.md). Retain the resolved settings, domain seeds and world key. Use a new save ID per visit. See [version handling](TERRAIN_SAVE_FORMAT.md).

| Index | Control | Increasing effect |
|---|---|---|
| 7 | Elevation | Raises the target from 103 to 202 m |
| 8 | Prominence | Strengthens the uplift relative to surrounding country before summit normalization |
| 9 | Placement | Moves the preferred anchor toward the coast |
| 10 | Ruggedness | Amplifies rock fluting and gullies |
| 11 | Ridges | Adds and raises subsidiary folds |
| 12 | Valley openness | Widens the trough |
| 13 | Lowlands | Lowers the countryside base by up to 13 m |
| 14 | Rock exposure | Raises the exposure score and reduces cover |
| 15 | Coastal steepness | Shortens the transition behind rocky shorelines |

## Order and cost

1. Run the Stage 3A proposals using the coastline key. Keep the exact area, component, erosion, ocean, margin, harbor and landing checks. The version 2 scanline flood labels full runs to reduce repeated neighbor testing on rejected proposals. Coast reuse within the browser is limited to a matching seed and unchanged first seven inputs. Share the immutable mask and candidates, rebuild signed distances and the original grade profile, then drop the reference to the previous plan. Obsolete requests stop between passes and periodically during uplift. The browser retains eight previews.
2. [Choose a mountain and ridge system](MOUNTAIN_GENERATION.md), then [cut a valley](VALLEY_GENERATION.md) and blend the uplands into the coast. Only principal land beyond 44 m changes height. This leaves even the outermost 36 m landing's axial neighbors untouched. The transition finishes 114–228 m inland according to the local grade and steepness control. Offshore and satellite heights stay intact. The shoreline sign, depth accesses, bays and silhouette therefore remain comparable across geological rerolls.
3. Compute [soil and exposure](GEOLOGICAL_MATERIALS.md), plan the ascent, rank scenic samples and shade the chart. No active voxel volume is required. The 8 m maps use 5.25 MiB plus 0.75 MiB RGB8 per plan. A full history holds 48 MiB of packed payload before sharing, scratch, textures and metadata. The byte channels are component, marine exposure, mountain, ridge and valley. Distance, height, grade and soil are float32.
4. When entering, upsample the height grid once with a separable, clamped cubic midpoint away from shore and linear midpoints near shore. The 4 m float image costs 4 MiB. Grade and cover each use a 1 MiB image. Workers sample native graph inputs in absolute coordinates across LODs. The graph adds local ledges and a recessed seam. The clipbox retains six levels at a 1024 m request. Secondary band distance rises from 48 to 64 samples in v2 to delay coarsening. The last level still samples every 16 m. This can simplify headlands even with smoother interpolation. The 2048 m survey view adds a 32 m level. No changes to 0.5 m samples, 16³ data, 32³ mesh blocks, Transvoxel, collision LOD or the sparse edit protocol.

See [measurements](STAGE_03B_BENCHMARKS.md), [geographical survey](GEOLOGICAL_DIVERSITY.md) and [query limits](GEOLOGICAL_QUERIES.md).

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

V4 introduces a variable mountain envelope, regional resistance and lowland benches. See [island character](ISLAND_CHARACTER.md) and [queries](REGIONAL_GEOGRAPHY.md).

## Salish v5

[Stage 4C](STAGE_04C_REPORT.md) leaves the accepted v4 plan intact and replaces its local ledge and incision functions in the native volume. Read the [diagnosis and field design](GEOLOGICAL_CORRECTIONS.md) and [formation guide](ROCK_FORMATIONS.md). Earlier saves retain their original samples.
