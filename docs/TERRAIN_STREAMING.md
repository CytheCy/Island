# Streaming contract

One VoxelViewer follows the walker. Native VoxelLodTerrain clipboxes drive viewer priorities, cancellation of obsolete work, loading and eviction. VoxelGeneratorGraph and Transvoxel run on native workers. Godot integrates results and collision shapes. The legacy octree lost collision after relocation in [Stage 2A](STAGE_02A_REPORT.md). It remains available for Lab comparison only.

| Requested radius in m | 64 | 128 | 256 | 512 | 1024 | 2048 |
|---|---:|---:|---:|---:|---:|---:|
| Levels | 3 | 3 | 4 | 5 | 6 | 7 |
| Coarsest spacing in m | 2 | 2 | 4 | 8 | 16 | 32 |

World.distance sets the request in meters. The volume receives twice that many samples. World.band defaults to 64 samples (32 m). Secondary distance is 48 samples in each coarser grid. Clipboxes round out to complete blocks. These parameters are targets, with minimum bands that can dominate small requests. Only LOD0 builds physics shapes. The shader decodes secondary positions and transition masks. Mesh optimization targets 42% of triangles at 0.009 error in hybrid mode. Smooth disables simplification. There is no temporal cross-fade or separate horizon mesh.

Moves coalesce to the latest target with 150 ms minimum spacing. A paused walker waits for local meshing, six quiet frames, a floor ray and a clearance check. Unsafe or missing ground triggers a surface query and retry. A timeout redirects to the meadow. Normal motion checks the next neighborhood before moving. Edits can briefly stop movement during local remeshing. The native scheduler controls queue depth. There is no independent byte quota. Test maximum queue depth and resident memory again as field complexity changes.

Transition tests compare actual and recomputed masks on active blocks and sample a distant physics ray. An enabled debug collision flag alone does not imply a physics shape. Small roofs and tunnels can disappear on coarse grids. Distant shoreline and land silhouettes require new inspection with representative geography and less fog.
