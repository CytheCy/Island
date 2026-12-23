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
