# Compare the three cuts of the headland

![Seven matching views in three columns](terrain-gallery.jpg)

Select **Terrain Lab** from either menu. Keep 155, 128 m and the grove enabled for the recorded composition. Press F6 repeatedly to compare views and F7 to return. For a direct comparison, run `./terrain.sh gallery`. Open `benchmarks/comparison/sheet.jpg` or the individual PNGs. ImageMagick montage is optional. Columns 1, 2 and 3 are blocky, smooth and hybrid. Rows show ground, shore, peak, forest, cliff, tunnel and overview. The fixed cameras live in lab/views.gd. They were framed for the default seed. Water animation and the instant of LOD convergence may differ.

## What is shared

The core study area spans 256 m across. Coordinates are Y up with sea level at zero. lab/field.gd builds one native VoxelGeneratorGraph. The meadow is near (0, 12) in XZ, the peak near (38, 34), the basin near (−32, 30) and the shallow bay near (0, −20). Walk north from spawn, follow the beach east, then look for the opening in the headland. A longitudinal cylinder with a varying radius cuts under the ridge, and a separate notch undercuts the cliff above the beach. With the editing tool, dig through the roof or put back the missing floor.

The graph combines the signed vertical offset from a shaped surface with three-dimensional cut fields by taking their maximum. It is a signed implicit field, only approximately a metric distance on steep slopes. The block path thresholds this same field. Both can contain multiple air and solid spans on one vertical line. The field uses an explicit phase derived from the seed modulo 997, so alternate seeds vary relief without moving every landmark. The grove uses the full seed. No Cedar Cove height queries define lab terrain.

The standard 0.5 m transform applies to geometry, collision and brush conversion. Each prototype uses the same six materials, world-space tint variation, ocean, warm sun and sky. Cedar trees reuse the cove's cone meshes and approximate trunks. The grove samples the original graph, so edits can leave roots floating. Disable it before starting a terrain-only run. The far test volume is synthetic continuation of the field. It does not define the shape or scale of a production island.

## Representation and tradeoffs

| | Blocky | Smooth | Hybrid |
|---|---|---|---|
| Native path | VoxelTerrain, VoxelMesherBlocky | VoxelLodTerrain, VoxelMesherTransvoxel | Same SDF and Transvoxel |
| Appearance | Regular shelves, high contrast strata, crisp steps | Continuous normals, curved profile, blended material borders | Simplified planes, face normals mixed at 86%, distinct edges |
| Editing | Write type IDs, air is zero | Add/subtract spheres and paint indices | Identical samples, simplified visible and collision geometry |
| Storage | Default 16-bit type | 16-bit SDF plus packed indices and weights | Same as smooth |
| Distant detail | Fixed resolution in this lab | 3–6 levels depending on test radius | Same, with mesh optimization |
| Main risk | Movement over 50 cm risers and near-field mesh cost | Soft-looking rock and LOD transitions | Small cuts can change shape after simplification |

[Block batching](https://voxel-tools.readthedocs.io/en/latest/blocky_terrain/) culls hidden faces and provides ambient occlusion. The stock mesher has no greedy quad merging. A custom merge would need compatible material, lighting and AO across the rectangle. Evaluate it only if the block style wins. The smooth paths use four packed material weights per vertex. The shader decodes the native transition mask and secondary position to join adjacent levels. Hybrid requests a 0.24 target triangle ratio with 0.025 error threshold. Neither is a guarantee of final triangle count or maximum collision displacement in meters.

## Alternatives and longer term risks

The [measured results](TERRAIN_BENCHMARKS.md) cover the extension only. A bespoke C++ GDExtension could prioritize predicted motion, produce greedy blocks, store compact edit deltas, use separate collision geometry and build coastal silhouettes from edited coarse data. It would require maintaining native Linux binaries across Godot releases, thread cancellation, mesh boundaries, collision lifetimes, streaming back pressure, LOD transitions, save migration and a visual toolchain. No speed or memory benefit has been measured for that option.

Voxel Tools already implements native graph execution, viewer priorities, workers, uniform-channel compression, selective storage, background meshing, editing, collision and multiple streams. It also couples the game to its voxel channel layout, graph node IDs, shader packing and export binaries. Pin before upgrading, regression-test exports and retain Island-owned generation parameters and data migration tests. A custom engine module would add a matching Godot fork and export-template build to those obligations.

For eventual construction, the block grid offers simple alignment. SDF terrain can still accept level pads, cut walls or foundation volumes with independent snapping and support rules. Those interactions need dedicated tests after choosing the visual direction. None of this implements construction.

## Inspection notes for seed 155

The block shore reads clearly at eye height and the tunnel has an immediately identifiable stepped vault. From the peak, the terraces compete with the silhouette and create high-frequency highlights. Smooth has the cleanest continuous beach and circular tunnel. The cliff reads like a rounded mass in shadow. Hybrid shows the strongest differences on the peak and near cliff, with planar tree-compatible shapes. At the forest edge and at a distance it can look very similar to smooth.

The cliff image also shows a row of triangular marks under a hybrid ledge. Treat this as a simplification or normal artifact to investigate. No open sky cracks stood out in these seven views. They cannot exclude transient LOD holes at grazing angles. The overview exposes the streamed edge and a few trees beyond the active ground. Very bright sand and distant grass, a visually repetitive water surface and abrupt rock-to-grass boundaries still need art work. Choose a direction from the full-resolution PNGs and moving views before locking the style.
