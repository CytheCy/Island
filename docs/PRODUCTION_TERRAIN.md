# Production Terrain Test

Stage 2B uses [the pinned Linux extension](VOXEL_DEPENDENCIES.md) on Godot 4.8 standard. Cedar Cove remains the default and the three Stage 2A volumes keep their own code and save format. Run `./install-lab.sh` once, then `./run.sh` and **Production Terrain Test**. Choose seed 155 and **Start fresh**. Save before switching scenes. A fresh run only replaces the seed's checkpoint when you press F5.

* Walk with WASD, sprint with Shift and jump with Space. Escape opens settings, F3 adds counters, F7 toggles a fixed overhead camera. Home returns to the meadow. F6 cycles the tunnel, undercut, summit, deep pit, beach, far land, seabed and meadow. Wait for each move to settle.
* F4 enables developer brushes. Tab selects dig, add, paint, level or smooth for left click. Right click adds. The wheel changes radius, 1–9 select materials, Z/Y undo and redo. Step away before filling or restoring ground. F5 commits the current view and terrain. F9 or **Restore checkpoint** reloads them.
* The synthetic field has a level origin, oscillating hills, a high cone, a steep shelf, a tubular gallery, a narrow roof, an undercut, a conical excavation and a sloped shoreline. The ocean is a visual plane at zero, including across excavations. There is no water simulation. The field tests a coordinate envelope. It has no target land area.

## Ownership

| File | Responsibility |
|---|---|
| production/world.gd | [Bounds and transforms](WORLD_COORDINATES.md), [seed domains](SEED_ARCHITECTURE.md), versions and view tuning |
| production/field.gd | Build a native graph once for SDF and material output |
| production/terrain.gd and test.tscn | [Viewer, clipboxes, LOD, collision](TERRAIN_STREAMING.md), relocation, diagnostics and save barrier. Reuse the coastal atmosphere and water helpers only |
| production/materials.gd and ground.gdshader | Registry, vertex material blend, transition vertices, color variation and faceting |
| production/editor.gd and queries.gd | [Editing and environmental queries](TERRAIN_API.md) |
| production/checkpoint.gd | [Version checks and commit protocol](TERRAIN_SAVE_FORMAT.md) over native SQLite |
| game/main.gd, production_controls.gd and walker.gd | Dynamic scene loading, controls and movement. Production mode alone adds a guarded step up to 32 cm, 49° floor limit, head offset recovery and a streaming gate |
| tests/production_test.gd and production_route.gd | Two-process integration and visible benchmarks. See [results](STAGE_02B_BENCHMARKS.md) and [memory](TERRAIN_MEMORY.md) |

Future geography can replace the field after incrementing its generator version. Keep the regional mask and its 4.5–5.5 km² land check outside the resident volume. Vegetation and rock placement can derive candidates by region and validate against current support. Roads and farms can sample elevation, normals, hardness and drainage inputs along a footprint. Buildings and harbors need additional clearance, slope and water-depth rules. Invalidate affected placements through the editor signal. None of those generators or gameplay systems is part of this scene.

## Stage 3A integration

[Generated geography](ISLAND_GENERATION.md) uses a separate graph when World.plan is present. The production test remains synthetic v2. Shared terrain setup selects the island's landing list, 1024 m request, distance shading, sea haze and checkpoint metadata. Clipboxes, SDF, editing, SQLite and player movement follow the same path. See [controls](ISLAND_PREVIEW.md) and [validation](ISLAND_VALIDATION.md). During island play, leave through the pause menu to switch scenes. Saving is explicit.

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

The synthetic test and Lab are unchanged. New procedural visits use [Salish v5](ROCK_FORMATIONS.md) with the [v4 planner](ISLAND_CHARACTER.md). The lower-level terrain, checkpoint and water interfaces continue to serve the catalog's previous versions.

## Stage 4A.1

For procedural plans only, the production controls own one [presentation](SALISH_VISUAL_STYLE.md) and an [inland cut check](DISTANT_MAINLAND.md). No additional voxel viewer, collision layer or generator version is involved. The [synthetic test](STAGE_02B_REPORT.md) keeps its original atmosphere and plane.

## Stage 4B.1

[Physical ground decoration](GROUND_DECORATION.md) attaches only to procedural visits. Its short-range cells follow the existing viewer. The [support checks](DECORATION_EDITING.md) consume LOD0 collision and native samples and listen to the same changed signal as freshwater. No checkpoint, recipe, collision or voxel schema changes.

## Stage 4C

[Native bedrock](GEOLOGICAL_CORRECTIONS.md) changes the signed field and its local cover in v5. The clipboxes and Transvoxel extraction remain shared. The v5 visit also owns a [bounded rock population](BOULDER_DISTRIBUTION.md). Its [collision](ROCK_COLLISION.md) is separate from the volume. Terrain editing remains authoritative for [support](ROCK_EDITING.md). Use `./tests/rocks.sh` for a disposable graphical write and read test.
