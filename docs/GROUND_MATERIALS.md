# Salish ground materials

**Ctrl+5** selects production Salish on a procedural island. Press **B** with the Art Style Lab active to switch just the ground between 4A.1 and 4B. **Ctrl+0** still selects Original Stage 3D. Use **M** for common daylight. The comparison never changes the active plan or brushes.

## What drives a surface

| Layer | Owner | Lifetime |
|---|---|---|
| Solid identity | [Registry](../production/materials.gd) and the extension's four packed IDs and weights | Editable 0.5 m samples, including sparse saved overrides |
| Environment | [Surfaces](../art/ground/surfaces.gd), the existing grade, height and damp maps, and current freshwater support | One island visit |
| Primary and secondary palettes | [Styles](../art/styles.gd) and Surfaces.PROFILES | Shared by all blocks |
| Mark shape, mineral relief and grouped variation | [Generated masks](MATERIAL_GENERATION.md) | Four finite, reusable tiles |
| Suitability, contacts, distance and response to light | [Surface shader](../art/ground/surface.gdshader) | Draw time |
| Controls | [Presentation](../art/presentation.gd), graphics settings and [local presets](VISUAL_PRESETS.md) | Per visit with optional local storage |

The volume retains the pinned Transvoxel displacement, per-block transition masks, existing simplification, clipboxes and collision. Styles 1–4 and the 4A.1 comparison still use the original [land shader](../art/land.gdshader). Both styled shaders consume the same live RGBAF table. Entries 0–18 retain their purposes in the reference path. The detailed path uses 16 for quality, roughness multiplier, moisture response and contact width, 19 for relief and diagnostic selection, 20–29 for secondary RGB and roughness, and 30–39 for detail scale response, density, wet darkening and relief. Values travel with the vertex weights. This avoids per-cell materials and parameter changes across block copies.

### Environment and distance

World X and Z index the original 512² fields at 8 m spacing, with a half-texel offset. The new RGBA8 region texture contains moisture, marine exposure, regional hardness and the strongest local harbor score with a 128 m taper. V1 and v2 use 120/255 humidity and no freshwater. Before v4 the hardness channel uses 128/255. The existing grade, wetland and sediment maps remain bilinear. No region tile ID enters a color formula.

On v3 and v4, non-suppressed 2 m water quads supply a separate R8 mask. It uses quad centers, so it needs no added half-texel shift. Edits update overlapping bits after the water system checks actual SDF support. The texture uploads only when a bit changes. Undo and reload follow the same support data. This mask approximates a damp edge. A bilinear neighbor can still contribute to a suppressed cell. The mask has no local water height, depth or simulation. Original height and actual surface orientation limit downward leakage. The physics and immersion queries remain authoritative.

World washes group similar colors at roughly 122, 18 and 1.8 m, with shorter wavelengths inside each. Local pigment recedes from 20 to 68 m. At 32–112 m grade and altitude take over from physical cover, as in the reference. Close edits can therefore disappear on distant hills. A fragment on the same terrain uses the same absolute coordinates on either side of a data block, including at negative X and Z.

### Contacts and inspection

A shape-preserving function changes the transition between mixed weights. A weight of zero or one stays fixed. A pigment offset is strongest midway through a contact. Grass also uses slope, gaps of exposed earth, moss and embedded gravel. Sand and gravel share an aggregate fraction. Clay shifts within the earth band. Waterline and sediment use separate ramps. A hard edge with no mixed samples cannot spread arbitrarily across neighboring triangles.

Open **F8 → Ground Materials**. Choose Grass, Earth, Beach, Shingle, Stream or Woodland. Close F8 to see the four adjacent samples, incline and vertical cut. Use **1–4** to approach a sample, **I** to see all four, **[ ]** to cycle sets and **R** to return to the walker. The isolated non-colliding cross section carries real packed IDs. Its climate gradients are controlled examples. Sampling it does not paint the island.

During a walk, aim the screen center within 16 m and press **I** with the lab active. The readout is a snapshot. It reports a solid LOD0 sample beneath the collision ray, a dominant visual description, interpolated humidity, geological class, nearest grade, hardness and effective material quality. Press I again to clear. A blend, narrow seam, high overhang or freshly remeshing cut can yield a different nearest sample. The description summarizes tendencies and cannot reproduce the exact fragment color. For placement use [live queries](TERRAIN_API.md).

Future canopy density can weight the [woodland](FOREST_FLOOR_MATERIALS.md) response. Farms and roads can supply disturbance masks and condition their placement on current slope, support and water. Keep visual coverage separate from persistence and gameplay classification. No such placement data is written in 4B.
