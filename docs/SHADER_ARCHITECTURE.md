# Shading on Compatibility

[Presentation](../art/presentation.gd) owns one visit. It retains the original material, sky and light values. Selecting 0 restores them. Voxel Tools makes per-block ShaderMaterial copies to hold transition masks. Replacing the volume material between the original and the shared art shader lets the extension preserve block-specific state. A 20×1 RGBAF texture shared by those copies supplies swatches 0–12 and four control vectors. Slider changes update that texture and water or environment parameters. The shader source stays constant. This relies on the pinned extension's material replication contract.

[Land](../art/land.gdshader) applies the same CUSTOM0 transition displacement as production before deriving world positions. CUSTOM1 is read-only. It combines geometric and smooth normals, reducing face weight at distance and on strongly divergent triangles. The four treatments share one fragment shader. The original production shader remains separate.

| Feature | Sampling and falloff |
|---|---|
| Regional exposure | 118 m noise cells, slope, aspect, moisture and elevation |
| Landscape patches | 17 m cells warped by the regional field |
| Surface | Around 1.39 m at default scale, with finer streaks in Painterly Hybrid |
| Fine breakup | Filtered noise and small marks, or 3D chips at 0.0625, 0.125, 0.25 and 0.5 m in Detailed Voxel |
| Distance | Flecks fade by 19 m and close variation by 68 m. The broader treatment reduces contrast and faceting across the cover transition |

A fixed seed generates one shared 256² RGBA8 random image with mipmaps, about 341 KiB including levels. Smooth fields use hardware filtering. 3D chip addresses offset the sample by the world height cell and avoid a dominant-axis switch on cliffs. Their contribution fades with projected footprint using fwidth. The two lower quality settings skip fine operations. Stylized quantization acts on value variation, leaving continuous position, daylight and haze. The sky uses a fixed directional gradient with three scales of the same random image and soft cloud thresholds. Its pattern stays fixed with camera rotation in world space. Sun rotation remains the Stage 3D value. Shadow blur is a requested Godot light property, subject to backend support and the player's shadow quality.

The [ocean](../coast/sea.gdshader) keeps its unshaded opaque plane. A shelf ramp and small filtered highlights avoid a second transparent pass. [Freshwater](../island/freshwater.gdshader) uses existing depth, flow flag and directional UVs, with grazing highlights, a translucent edge and lower distant ripple amplitude. Geometry, visibility range, depth queries, UVs and suppression remain unchanged. The original water branches are selected by default. Animated ripple phase is live across comparisons.

## Stage 4A.1

The procedural visit creates one Presentation as the terrain enters the scene. F8 uses that instance. [Salish](SALISH_VISUAL_STYLE.md) adds a fifth branch and uses entries 17 and 18 for eight extra land parameters. A seeded 1536 × 1 RGBA8 profile goes to the [sky](DISTANT_MAINLAND.md). Original sky fog influence is restored when leaving the full Salish sky. No material or shader is constructed on each camera turn.

## Stage 4B

Production Salish uses a [dedicated shader](../art/ground/surface.gdshader), [packed masks](MATERIAL_GENERATION.md) and a 40-entry live table. The preceding description applies to the 4A.1 reference and earlier experiments. See [data flow](GROUND_MATERIALS.md).
