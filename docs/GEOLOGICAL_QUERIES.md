# Geological queries

Use meters, Y up, X east, Z south. Supply Vector2(x,z). Bounds are half-open from −2048 to 2048 on both axes. Angles are radians. Outside the domain plan queries return an empty dictionary.

## Original plan

On a Salish v2 island, call `terrain.config.plan.query(p)` anywhere, independent of chunk residency. The original [geography fields](GEOGRAPHICAL_MAPS.md) remain. Grade represents geological exposure inland. The beach and cliff tendencies are meaningful only near shore. Each query reads a nearest 8 m cell and immediate neighbors plus the short harbor list. Horizontal quantization can be 4 m per axis. This is a regional estimate with no fixed vertical error bound. A bilinear or cubic midpoint, voxel quantization, ledges or a changed block can shift actual ground.

| Field | Meaning |
|---|---|
| height, depth | Original planned elevation and positive water depth in m |
| normal, slope | Upward unit vector and inclination, centered differences over a 16 m span |
| curvature, roughness | Five-point Laplacian in inverse meters and its magnitude times 8 m, a dimensionless bending proxy |
| drainage | Unit downhill XZ direction, zero on exactly flat ground. No routing or water balance |
| region, geology | Existing address tile and dominant class Ocean, Shore, Massif, Vale, Ridge or Country |
| ridge, valley, mountain | Relative regional influences in [0,1], quantized in steps of 1/255. Larger means closer to an influential feature |
| rock, soil | Exposure score [0,1] and cover estimate in m. Ignore soil offshore |
| traversability, lowland, agriculture | Relative scores [0,1]. Grade ease, then low elevation, then cover and shore setback. No ownership, access or yield guarantee |

Use `plan.route` for the candidate ascent and `plan.views` for named inspection candidates. These Vector3 positions include 1 m allowance. `plan.visibility(site)` returns visible sample counts over 2048 probes. Avoid evaluating visibility every frame.

## Current terrain

Call `terrain.queries.geology(p, terrain.config.plan)` on the main thread for a sparse probe. The result contains the planning dictionary, original_elevation from the native graph, elevation from current terrain, current slope, normal, drainage, material, modification and support flags. The highest crossing uses a floored 0.5 m XZ column and vertical interpolation. This reads loaded editable LOD0, otherwise SQLite with generator fallback. Wait for eviction writes before querying distant edits. This is sample authority, not an exact physics triangle intersection. Use a collision ray after mesh readiness for the walker and point probes for undercuts. Empty results mean unavailable. Current slopes use a 1 m span. Invalidate downstream decisions on editor.changed and validate whole footprints before future construction.

## Stage 3C

New islands use [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.
