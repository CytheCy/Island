# Independent rock geometry

[Forms](../art/rocks/forms.gd) builds ten deterministic variants for each of eleven families. The local X axis has a nominal length of one. A seeded superellipse exponent, cross-section, tilt, phase, surface amplitude and skew vary the mass. Increasing detail resamples the same underlying profile and harmonic distortions. The irregular rings move sideways with height. Top and bottom poles sit off center. Facet normals blend toward radial normals most strongly on worn stones. Triangle winding follows Godot. No imported mesh or runtime package is involved.

| Family | Profile |
|---|---|
| Glacial oval | Broad, softer normals and skewed crown |
| Flat slab | Low, wide weathered table |
| Joint block | Steep angular flanks |
| Keel | Narrow, long and tilted |
| Split stone | Two adjacent, unequal broken masses |
| Beds | Overlapping, offset layers |
| Surf worn | Low, rounded upper faces |
| Embedded | Substantial shoulder with extra burial |
| Quartz breccia | Irregular chipped outline |
| Erratic | Tall broad block reserved for exceptional lengths |
| Talus | Large central wedge with two smaller flanking fragments |

Each piece uses 6 × 3, 10 × 4 or 16 × 6 circumferential samples and bands, giving 36, 80 or 192 triangles. The split and beds use two pieces, the talus three. A visit caches only used meshes and medium hulls in [Library](../art/rocks/library.gd). There are at most 330 mesh keys and 150 hulls per library. The F8 gallery uses a separate temporary cache. Each visible object has a transform and a shallow material copy sharing the shader, wash and live controls. This trades additional draw calls for individual culling, identity, inspection, shadows and precise collision association. Stage 4B.1 continues to batch the much denser centimeter detail.

Run `./run.sh --headless -s tests/rock_forms.gd` to check all variants for reproducibility, unique arrays, finite nondegenerate faces and unit normals. The [visual guide](STAGE_04C_VISUAL_COMPARISON.md) links the comparison sheets.
