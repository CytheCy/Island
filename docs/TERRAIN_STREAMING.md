# Streaming contract

One VoxelViewer follows the walker. Native VoxelLodTerrain clipboxes drive viewer priorities, cancellation of obsolete work, loading and eviction. VoxelGeneratorGraph and Transvoxel run on native workers. Godot integrates results and collision shapes. The legacy octree lost collision after relocation in [Stage 2A](STAGE_02A_REPORT.md). It remains available for Lab comparison only.

| Requested radius in m | 64 | 128 | 256 | 512 | 1024 | 2048 |
|---|---:|---:|---:|---:|---:|---:|
| Levels | 3 | 3 | 4 | 5 | 6 | 7 |
| Coarsest spacing in m | 2 | 2 | 4 | 8 | 16 | 32 |

World.distance sets the request in meters. The volume receives twice that many samples. World.band defaults to 64 samples (32 m). Secondary distance is 48 samples in each coarser grid. Clipboxes round out to complete blocks. These parameters are targets, with minimum bands that can dominate small requests. Only LOD0 builds physics shapes. The shader decodes secondary positions and transition masks. Mesh optimization targets 42% of triangles at 0.009 error in hybrid mode. Smooth disables simplification. There is no temporal cross-fade or separate horizon mesh.

Moves coalesce to the latest target with 150 ms minimum spacing. A paused walker waits for local meshing, six quiet frames, a floor ray and a clearance check. Unsafe or missing ground triggers a surface query and retry. A timeout redirects to the meadow on the synthetic test. Procedural islands offer a retry or another landing. Normal motion checks the next neighborhood before moving. Edits can briefly stop movement during local remeshing. The native scheduler controls queue depth. There is no independent byte quota. Test maximum queue depth and resident memory again as field complexity changes.

Transition tests compare actual and recomputed masks on active blocks and sample a distant physics ray. An enabled debug collision flag alone does not imply a physics shape. Small roofs and tunnels can disappear on coarse grids. Distant shoreline and land silhouettes require new inspection with representative geography and less fog.

[Stage 3A](STAGE_03A_BENCHMARKS.md) requests 1024 m by default for six levels. The viewer remains tied to the player in ordinary play. On islands the first harbor landing replaces the synthetic recovery meadow. Coarse surface shading approximates cover using the grade image, so inspect painted and excavated surfaces nearby.

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

V4 retains the 1,024 m request, 0.5 m base and six levels. The hybrid mesh optimization error threshold is 0.006. Water batches can remain visible to 640 m. [Frame timings](STAGE_03D_BENCHMARKS.md) separate walking from integration and relocation.
