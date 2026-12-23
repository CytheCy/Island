# Island • Stage 2B completion report

## Decision

Retain Godot Voxel Tools, clipbox streaming and the hybrid treatment for the next terrain experiments. **The foundation supports a full-size synthetic test. Full-island performance and visual readiness remain unproven.** The 30-minute run met the P99 and incremental RSS targets and approximately sustained the 60 FPS goal. It missed the P95 target. No Stage 3 geography, forest, agriculture, road, settlement, inventory or building system was added.

## What shipped

* [Production Terrain Test](PRODUCTION_TERRAIN.md) is a separate scene with its own native field, materials, editor, environment queries, diagnostics, controls and persistence. Cedar Cove remains the default. The three optional Lab prototypes, their fixed tests and their disposable replay format remain available.
* Standard Linux x86-64 Godot 4.8 stable 6b1d9928d and [Zylann's verified 1.7x GDExtension](VOXEL_DEPENDENCIES.md) supply the native worker pool, graph, SQLite stream and Transvoxel. No new runtime dependency. Compatibility and the user's VSync, FOV, sensitivity and render scale settings are retained.
* [World coordinates](WORLD_COORDINATES.md) cover 4096 × 4096 m horizontally and −96 to +224 m vertically, with sea level at zero and the finest SDF spacing fixed at 0.5 m. [Seed derivation](SEED_ARCHITECTURE.md) separates 16 future domains. Only the synthetic elevation phase is used today.
* [Streaming](TERRAIN_STREAMING.md) uses 16³ data and 32³ mesh blocks, four LODs for 256 m requests and LOD0 collision. Higher radii add progressively coarser grids. The 32³ choice reduced draws and improved frame pacing in the measured route. The 16³ option built individual blocks faster. No second distant renderer was justified by the available evidence.
* [Developer edits](TERRAIN_API.md) include dig and fill spheres, excavation by overlapping strokes, material paint, local box leveling, smoothing, and up to 16 undo or redo records. The tool rejects fills that might intersect the player. An invalidation test removes a temporary unsupported marker. The movement gate waits for local meshing. Relocation checks collision and clearance before releasing the walker.
* [Checkpoints](TERRAIN_SAVE_FORMAT.md) use versioned metadata, checksums, alternate database copies and a manifest rename. A second process compared player position and both rotations exactly before the next physics step. It checked occupancy, material, collision and a coarse edited sample. The suite also checked eviction, remote queries, return travel, interrupted publication, bad checksums, version mismatches and scene cleanup. Save before quitting or switching.

## Measurements

The [full benchmark tables](STAGE_02B_BENCHMARKS.md) include renderer, display conditions, mesh comparison, edit and save timings, movement and stress results. [Memory notes](TERRAIN_MEMORY.md) distinguish process memory, overlapping native and graphics counters and missing attribution.

* On the Intel 155U laptop at 1600 × 900 Medium with VSync, the uninterrupted 1,800-second viewer traversal covered **22.28 km**, 107,978 frames, 59.99 FPS, 16.68 ms median, 18.48 ms P95, 18.88 ms P99 and 46.69 ms maximum. Seven frames exceeded 33.33 ms. This was aerial streaming, with walking and physics exercised separately.
* Peak process RSS was 311.6 MiB, about 63.0 MiB over the retained-cove baseline. RSS grew 5.5 MiB during the sample. The worst sampled task sum was 4,183. The final queue was empty. The trace supports bounded residency over this workload. It does not prove a hard bound under arbitrary edits and exploration.
* An earlier interrupted run ended at 850 seconds. Several short runs also ended without a result. All were repeated from the beginning. Those incomplete samples were excluded.
* A repeat headless check exposed unreliable floor contact at the vertex of the conical excavation. Synthetic generator v2 caps the depth to make a walkable bottom. The 30-minute and unsynced distance runs used v1. Their flight paths avoid the changed pit floor. The full-duration run was not repeated after this local correction.

## Verification results

| Test | Outcome |
|---|---|
| `./test.sh` and `./test.sh --graphics` | Passed smoke and settings, inspected menu, settings, shore and pause captures. An isolated extension-free headless copy also passed |
| `./test-lab.sh` and `./test-lab.sh --graphics` | Passed all three comparison volumes |
| `./benchmark.sh` | Cedar Cove passed Forward+, Mobile and Compatibility. Final Compatibility repeat with sync off averaged 528.88 FPS, P50/P95/P99 1.89/2.19/2.78 ms |
| `./production.sh test` and `./production.sh graphics` | Both v2 write and read processes passed with clean exits. Eight settled transfers including the revised pit at Y −46.49 m passed. Four LODs and 88 transition masks were observed at spawn |
| Edits and saves | First dig/fill collision 47.96/33.48 ms. Sixty alternating strokes passed across block boundaries. Two 72 KiB database snapshots took 117/103 ms. Restoring to walkable state took 559 ms |
| Inspection | Checked eight production views including the tunnel, cliff, summit and pit. A thin pale diagonal remains visible on the far meadow. Its cause is unresolved |
| Remaining coverage | No AC repeat, simultaneous writers, release export of production, full GPU attribution, matched 16³ visual survey or exhaustive seam, obstacle and thin-roof test |

## Inspection and limits

The initial summit capture exposed a black sky band beneath the horizon. Matching the lower sky to the coastal haze reduced it. Lower cliff faceting, a smaller simplification error and slope-dependent rock color reduce the triangular cliff pattern. A flat ocean edge, coarse summit silhouettes, shading bands, repeated synthetic relief and abrupt material changes can still be visible. A narrow tunnel can vanish in coarser LODs. The test does not certify crack-free transitions at every angle or preserve arbitrary floating fragments after digging. There is no simulation of water in caves.

The integration tests sample points and transition masks. They cannot establish continuous collision at every speed or geometry. Collision latency is measured with physics rays. Worker build times, exact mesh presentation, collision bytes and per-job memory remain uninstrumented. Synchronous remote queries and whole-database checkpoint copies can stall at scale. Single-writer local saves have no automatic migration or recovery after a bad committed file.

## Explore and next decisions

Run `./install-lab.sh` once if needed, then `./run.sh`. Choose **Production Terrain Test**, seed 155 and **Start fresh**. Walk with WASD, sprint with Shift and jump with Space. F3 shows metrics, F6 travels, F7 toggles overhead, Home recovers, F4 enables editing, Tab selects the operation and the wheel sets radius. Use F5 to commit and F9 to restore. See [controls](PRODUCTION_TERRAIN.md) for the full list.

Before scaling to 4.5–5.5 km² of land, repeat with representative surface complexity and open sightlines, quantify grazing seams and distant roof loss, budget queue bytes and tune synced pacing. Run multi-hour edited-world tests and failure injection for disk-full and abrupt shutdown. Establish a migration path, validate larger checkpoint costs and measure future decoration headroom. The generation envelope alone says nothing about the eventual island footprint.
