# Island · Stage 4B field report

**Production Salish now uses procedural ground on new and saved islands.** To see the change, open seed 158, press F8, close the tuning panel and press **B** at the landing. The comparison keeps the same coast, sky, sun and water. Press Ctrl+5 to restore production Salish.

[Comparison gallery](STAGE_04B_VISUAL_COMPARISON.md) · [Interactive split view](../benchmarks/ground/index.html) · [Walking clip](../benchmarks/ground/walk.mp4) · [Measurements](STAGE_04B_BENCHMARKS.md)

## 1. Architecture and scope

The [ground system](GROUND_MATERIALS.md) adds a visit-owned surface resource, a dedicated Compatibility shader, four original mipmapped tiles and two environmental textures for hydrological islands. The same Transvoxel vertex attributes carry four editable IDs and weights. The shader mixes the physical pigments with the site's climate, geology and current support. Every shader copy shares the texture controls.

The 50% Painterly Hybrid, 30% Natural Pacific Northwest, 15% Detailed Voxel and 5% Cozy Storybook priorities guide color and mark selection. The 4A.1 shader remains available. There is no change to the geographical algorithms, recipe or checkpoint schema, saved IDs, SDF, 0.5 m resolution, streaming limits, collision system, walker, mainland, or water simulation. Cedar Cove, Terrain Lab and the synthetic production test keep their own rendering.

## 2–5. Material families and beach variety

* [Grass](GRASS_MATERIALS.md) has olive, meadow and fern fields, straw on dry exposed slopes, deeper damp turf, interrupted moss and gaps with earth or gravel. The directional range comes from short tapered marks in differently oriented groups. The high, coastal, sparse and mature appearances are continuous mixtures.
* [Soil](SOIL_MATERIALS.md) preserves the dark humus, warmer weathered subsoil, mineral clay and stone section. Fine cracks and clumps, mixed sand and small stones modulate the earth. Wet soil loses value and roughness. The clay range includes both red-brown and gray.
* [Sand and gravel](BEACH_MATERIALS.md) use intermittent wavelets, shell chips, fine grit and rounded irregular mineral fragments. Two aggregate scales can overlap. Slate, muted browns and pale minerals use a separate warmth mask and baked shallow slopes.
* Coastal stretches respond to grade, regional hardness, exposure, nearby sheltered water, sediment and the actual physical mix. The result ranges from sheltered tan sand through cool or darker sand to coarse shingle and weathered rock. At a stream mouth the silt matrix can supersede the beach treatment. The added coastal checks on 157 and 160 complement the original eight islands.

## 6–9. Moisture, woodland, deposits and transitions

Moisture follows the 8 m soil and wetland estimates. A separate filtered mask follows supported 2 m water quads, including suppression after a dig and on reload. Wetland suitability can produce damp turf without any pool. Tide darkening follows sea level, orientation and irregular local pigment.

The [Woodland study](FOREST_FLOOR_MATERIALS.md) demonstrates moss, sheltered earth, needle and leaf litter, decomposing bark and fine root accents on a shared topsoil section. Forest distribution remains unassigned. It is a developer sample only.

Inland sand and gravel pick up a darker sediment matrix on upward-facing ground. This reduces the pale ribbon at 158 and 845306. Pigment moves contacts mainly where physical weights already overlap. Separate altitude and water ramps vary shoreline width. Completely discrete contacts, old channel geometry and simplified distant cover still constrain the result.

## 10–11. Cuts and movement

The matched 158 and 845571 cuts show top layers, clay and cooler underlying rock. The 158 stream and sand cuts exercise different physical IDs. A vertical laboratory wall exposed stretched aggregate in the first pass. A separate vertical projection corrected it. A thin brown triangle on 845310 also prompted a slope adjustment. The final downward view preserves the straw there. The beach cut still intersects the ocean plane at Y = 0.

The restart fixture centered a dig at X = −320 m, Z = −144 m after add, smooth, level and clay paint. It suppressed water at a separate pond. Both XWayland and native Wayland verified the physical samples, exact suppression image, unchanged plan and metadata, six active LODs and 141 active transition masks. The rendered view after a fresh process matched the original samples at zero mean absolute channel difference. The contact-width control changed the image.

The paired walk follows a common downward look and rapid turn. Marks travel with the terrain and soften in the distance. Subtle grazing-angle loss, occasional hard edges and small simplifier creases remain. The clip and short reference views do not establish stability for every seed, speed, display or custom scale. There is no reduction in the 1,024 m walking request.

## 12–13. Inspection and evidence

Use `./art.sh` or **F8** in ordinary island play. Select **Ground Materials** and a sample set. Close the panel. **1–4** approach individual samples, **I** shows the whole section, **[ ]** cycle sets and **R** returns to walking. During a walk, **I** identifies the nearest supported solid under the screen center, dominant visual class, environmental inputs, collision LOD and effective quality. **B** toggles the 4A.1 ground. **M** changes comparison lighting. **Reset style** returns to factory settings. The [quality guide](MATERIAL_QUALITY.md) covers the controls. The old Salish format-1 key set loads with defaults for the new fields.

The [gallery index](STAGE_04B_VISUAL_COMPARISON.md) links all 13 sheets in `docs/ground/`. The 59 standard and four native pairs, 288 motion frames, MP4 and slider viewer live under `benchmarks/ground/`. All 28 archived poses matched. The six controlled lab pairs show how the physical base responds to the new treatment. They are separate from geographical evidence.

## 14–16. Throughput, memory and first draw

On the target Intel laptop the same-session uncapped sweep fell from 269.81 to 224.51 FPS, retaining 83.2%. The new synchronized sweep averaged 60.00 FPS. Draw counts matched. The [profile](STAGE_04B_BENCHMARKS.md) gives distributions, outlier attribution, power conditions and individual feature probes. The [baked resources](MATERIAL_GENERATION.md) and additional environmental textures account for about 22.33 MiB of texels at v4. The local masks and CPU copies add process memory.

Cold direct entry took 3.218 s. A manual Original-to-Salish change with isolated caches took 1.778 s through drawing, exceeding the 1.488 s reference. The first draw dominated the delay. Switching different terrain programs also raised the median warm submission cost. Ordinary visits select the production style while loading. The initialization measurements include driver and presentation work.

## 17. Sustained verification

One uninterrupted graphical run on December 30 recorded **107,964 frames in 30 minutes**, 59.98 FPS, P50 16.634 ms, P95 18.020 ms and P99 18.861 ms. The 4A.1 baseline was 59.98 FPS with 16.673, 17.835 and 18.567 ms respectively. The P95 target remains open. The first attempt on December 29 ended before the full duration and was excluded.

The route covered 8.60 km, including an ascent, wet and dry sites, stream margins, beach, terrain edit, developer moves and a six-minute flight. Walking peaked at 22.884 ms, sprinting at 28.799 ms and ascent at 22.907 ms. The 200.249 ms peak occurred during relocation to Wetland. The brush reported 29.1 ms and changed collision after 83.6 ms. There were no missing-support or unmeshed-ground events.

Prepared entry took 2.067 s, including 111.6 ms of new mask and map work. Incremental HWM was **170.8 MiB**, compared with 169.9 MiB previously. RSS growth over the timed route was 33.8 MiB. The whole laptop averaged about 13.8 W on Balanced battery power. See [full distributions, limitations and commands](STAGE_04B_BENCHMARKS.md).

## 18. Regression record

* The [new two-process test](../tests/ground_test.gd) passed at 1600 × 900 on XWayland and 1596 × 893 on native Wayland. It exercises resource presence, fallback selection, old presets, quality, identification, lab navigation, environmental interpolation, signed coordinates, cuts, saved water suppression, LOD masks, image differences, cleanup and clean exit.
* The existing art checks passed headlessly and graphically on both display backends. They include 108 style changes at a fixed pose. Twenty repeated island entries released their presentation and support texture. The final ten-seed capture pass also checked cleanup. The prior terrain and water generators restored through the legacy art checks and separate four-generation restart test.
* Smoke and settings round trips, production terrain write/read, Terrain Lab headless and graphics, plan, geology, hydrology, character, recipe examples, island integration, separate saved worlds and four approach corridors passed. All four corridors reached 25/25. The first graphical Terrain Lab replay reported floor and replay errors. The unchanged suite passed in a fresh window. The source of that transient failure remains unisolated. Cedar Cove's Compatibility circuit recorded 520.07 FPS uncapped, P95 2.23 ms. These are separate regression checks.
* Automated measurements cannot establish long-session input comfort, exhaustive placement suitability or leak freedom. Shader behavior was checked on this machine. Other drivers, packaged exports and maximum-load edits require their own checks.

## 19. Remaining limitations

The same short texture can still be recognized in large uniform areas. Fine relief is an illusion. The dominant projection can change at steep corners. The bright side of the driest hill retains a strong straw cast. Some loose-earth patches and contacts follow the original simplified triangles. The old cover approximation can hide a distant paint stroke. Moisture is a regional estimate plus local surface support. The ocean plane can intersect an open beach dig. Suppressed water can leave angular gaps. The first cold style switch, repeated volume-material swaps and long developer moves remain performance concerns.

## 20. Recommendation for Stage 4B.1

Start a separate, opt-in comparison of sparse ground decoration against these plates. Select a small deterministic subset of locations from current material, moisture, grade and supported surface. Keep a strict nearby instance budget and invalidate only the area touched by edits. Check the identical camera sweep and 30-minute route before widening coverage. Stage 4B ends at surface shading and the inspection tools. No physical scatter, vegetation, road, building, weather, water simulation or geometry development was started.
