# Manual graphics scalability

Low, Medium and High remain the three presets. Default Medium targets 1600 × 900 at full scale on the Zenbook. Quality binds visual choices at visit creation and on Apply. Render scale, VSync, style and the ground details switch remain independent. No automatic quality changes or additional performance tier.

| Existing controls | Low | Medium | High |
|---|---:|---:|---:|
| Directional shadows | off | 39 m | 75 m |
| Decorative density multiplier | 0.29 | 0.67 | 1 |
| Decorative range / nominal batch budget | 8 m / 2500 | 16 m / 5000 | 24 m / 10000 |
| Salish finish | reduced pigment and relief | fine marks, shingle and relief | extra rotated micro samples |
| Maximum boulder mesh level | 1 | 2 | 2 |

The new **Salish material** and **Island decoration** choices follow Preset by default. Choose Low, Medium or High for either independently. Decoration selects density, range, geometry, shadows and capacity from the existing detail profiles. Ground details can still disable them. F8 has finer temporary controls. Salish material affects the detailed Salish shader and respects the art preset's own quality ceiling. Settings use two new optional integers in the existing local config, 0 for inherited and 1–3 for explicit levels. Other keys and world formats are unchanged.

The detailed terrain shader now binds the 13 fixed Salish pigments from the existing art palette as one uniform array. Both vertex weight mixing and fragment blending reuse it. The shared floating point texture still supplies live controls, profile rows and rock tuning to native material copies. No change to transition displacement, world-space sampling, derivative normals, seams, shadows, shoreline blending, mainland direction, scale or fog. See [paired measurements](STAGE_04C3_BENCHMARKS.md).

## Where to scale next

| Future presenter | Candidate manual controls | Invariant |
|---|---|---|
| Canopy | decorative fill, impostor distance, geometry, wind and shadow reach | cuttable tree record, health, collision and removal |
| Understory | grass density, flower and shrub clusters, far coverage | harvestable plants, crop timing and placement |
| Buildings | exterior LOD, window and room visibility, interior lighting | doors, occupancy, possessions and navigation |
| People and animals | draw range, skinning, animation update frequency | identities, time, interaction and movement |
| Vehicles and machines | mesh LOD, light count, reflection distance | physics, cargo, route reservations |
| Atmosphere and water | weather particle density, cloud shading, surface ripples, lights and reflections | rainfall, soil moisture, water volumes and crossing rules |

Use visit-scoped presenters and stable world IDs. Cull only presentations and purely decorative instances. Render quality must never modify authoritative obstacle creation, simulation tick order, saves, generation, transforms or interaction outcomes. Test changes while standing on a physical boulder and after restoring a modified island. Keep Medium sight lines. Broaden High and add Ultra on dedicated GPUs when the richer passes exist and measured time, memory and visible improvements warrant a tier.
