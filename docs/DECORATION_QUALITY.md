# Ground detail controls

Use **Settings → Ground details** to save an on/off preference independently of Quality. Turning objects off retains the existing painted terrain, water and lighting. The selected engine renderer stays unchanged. The production presets are in [Stream.PROFILE](../art/details/stream.gd).

| Preset | Density factor | Maximum reach | Cells | Record budget | Geometry | Shadow casters |
|---|---:|---:|---:|---:|---|---|
| Low | 0.29 | 8 m | 9 | 2,500 | 0 | None |
| Medium | 0.67 | 16 m | 25 | 5,000 | 1 | None |
| High | 1.00 | 24 m | 49 | 10,000 | 2 | Larger stone families and driftwood |

The budget is a ceiling divided evenly across cells, rounded down, with a further 128 per-cell cap on Low. Actual ceilings are 1,152 / 5,000 / 9,996. No padding with synthetic objects occurs. A 3 cm item reaches roughly 5.3–6.8 m. Larger objects use up to the preset maximum. The final 26% of each individual range contracts toward the ground. Placing objects farther out would risk the transition away from LOD0 collision and submit more small geometry than this scale warrants. Existing materials carry the view beyond this ring.

## Inspecting a visit

Open F8 on an island. The scrolling Ground Details section includes the object gallery, enable and Cells checkboxes, density, Stone, Gravel, Shell, Organic, Moss, Distance in meters, Geometry, Shadows and Seed. The density multipliers run from 0 to 4. Organic includes loose soil. Seed is a decoration-domain offset. Shadow levels 0, 1 and 2 select off, selected families or all. The existing sun must also cast shadows. Cell markers indicate corners. These experiments do not write to the world, named presets or graphics preferences.

Close F8 to resume. Press G to toggle at the current pose. Press B separately to compare the underlying Salish shaders. Choose a family for three enlarged variations, or a Ground Materials set for actual-scale groups. Use brackets to browse and R to resume. F3 shows [counters and estimates](DECORATION_STREAMING.md).

The shared shader uses opaque direct and ambient lighting, fog, vertex value modulation near each base, roughness 0.87 and specular 0.18. The meshes receive scene shadows. Base darkening provides a weak contact cue without a projected disk. Small pieces lack a distinct cast shadow on Medium. Thin edges and very low sun angles remain worth inspecting.
