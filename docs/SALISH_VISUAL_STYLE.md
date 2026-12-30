# Salish · production daylight

The view from a trail should read in three distances. Underfoot, small angular changes reveal grain and buried stone. Across the valley, broad irregular color changes describe damp hollows, pale dry grass and cool outcrops. Beyond the coast, blue water and a few faint ridges leave most of the horizon open.

The approved priorities are **50% Painterly Hybrid, 30% Natural Pacific Northwest, 15% Detailed Voxel and 5% Cozy Storybook**. They describe the visual decisions. One palette, one set of lighting parameters and a single land shader branch implement the result. Each influence can be adjusted without evaluating the four experiments as finished images.

## Choosing a treatment

Use **Settings → Island style → Apply and return** to change the base for ordinary visits, including existing saves. No setting means Salish. F8 opens live controls on that visit. Ctrl+0 restores the original reference, Ctrl+1 through Ctrl+4 load the experiments and Ctrl+5 returns to Salish. Press M with the panel closed to hold lighting, fog and sky at the Stage 3D values. Reset style restores the selected factory settings. See the [lab guide](ART_STYLE_LAB.md) and [preset format](VISUAL_PRESETS.md).

The dedicated lab launcher remembers its comparison in a separate file. A comparison alone leaves the ordinary graphics preference alone. Save any custom tuning before switching or reloading. The lab loads named presets manually.

**Visual style 5 is an index in [art/styles.gd](../art/styles.gd).** Geographic Salish versions 1, 2, 3 and 4 select their existing generators in saved-world metadata. The rendering choice consumes an accepted plan and the existing material IDs. It has no field in the generator configuration, checkpoint or recipe. Cedar Cove, Terrain Lab and the synthetic terrain test retain their own presentation.

## Reading the ground

The [land shader](../art/land.gdshader) preserves the extension's transition vertex adjustment and material weights. It uses the grade, wetland and sediment textures plus the regional moisture map for v3 and v4. Older worlds use neutral moisture. Physical material identity controls the near field. At 32–112 m a grade and altitude approximation progressively takes over. See [material architecture](MATERIAL_ARCHITECTURE.md) for the tradeoff on distant cuts.

Painterly Hybrid projects height into XZ and skews the result into a stroke with frequencies 0.08 and 0.29. This can compress one axis, especially on sloping ground. Its additional height-based stone wash accentuates the direction. The streaks change between styles at a fixed camera and mesh. This implicates the projected signal. Grid creases, coarse deposits and ledges persist when that signal changes.

Salish uses an orthogonal reflection across a diagonal plane to reorient world XYZ. Two bilinear reads from decorrelated slices of the shared noise map and a smooth height interpolation form one three-dimensional wash. All axes have the same nominal scale. A regional field around 112 m perturbs roughly 16 m patches, which in turn bend the smaller wash. This avoids selecting a dominant face and the three separate planar projections of triplanar shading. The two-slice cost is included in the [matched runs](STAGE_04A1_BENCHMARKS.md). An independent triplanar benchmark was outside this pass.

Near chips use 3D integer cells, projected footprint filtering and a smooth reduction over 16–68 m. Larger chips remain at quality 1, with a second scale at 2. Quality 0 retains the broad wash. The small wash uses explicit base-level sampling, so very small custom scales at a grazing angle can still shimmer. The geometry and 0.5 m editing grid stay fixed.

## Daylight and future work

Keep cool ambient fill in shadows, warm direct light, a blue zenith and a near-neutral bright horizon. Set off gray rock against earth and preserve blue water against both banks. The broad sky groups use the same world-direction noise as Natural Pacific Northwest with a slight low-frequency warp. The existing sun direction remains fixed.

* **Materials** should respect current material IDs at close range and keep damp and dry regions legible across LODs. Compare changes in both lighting series before adding stronger detail.
* **Vegetation** should follow the regional moisture and exposure cues. Use grouped shapes and reserve fine contrast for nearby leaves and grass.
* **Architecture** should use weathered natural colors that separate roofs and walls from surrounding slopes. Check silhouettes from both land and water.
* **Environmental lighting** should coordinate the ocean edge, mainland visibility and fog color. Reserve strong golden light for low sun. Heavy fog can drive mainland visibility to zero.

The [palette](SALISH_PALETTE.md), [mainland notes](DISTANT_MAINLAND.md) and [capture series](STAGE_04A1_VISUAL_COMPARISON.md) provide the references. These future systems have no implementation in 4A.1.

## Stage 4B

For production ground see [the new treatment](GROUND_MATERIALS.md) and [comparison plates](STAGE_04B_VISUAL_COMPARISON.md). Use B in the lab to return to the ground described above.
