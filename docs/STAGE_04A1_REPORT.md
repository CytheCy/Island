# Island · Stage 4A.1 field report

**Salish is the default presentation for ordinary procedural island visits.** Open Settings → Island style for a persistent choice. Press Ctrl+5 to compare Salish, F8 to tune and M with the panel closed for Stage 3D lighting. Ctrl+0 restores Original Stage 3D. All four experiments remain playable. The dedicated lab launcher keeps its own previous selection.

[Matched comparisons and horizon gallery](STAGE_04A1_VISUAL_COMPARISON.md) · [Visual direction](SALISH_VISUAL_STYLE.md) · [Palette](SALISH_PALETTE.md) · [Mainland](DISTANT_MAINLAND.md) · [Benchmarks](STAGE_04A1_BENCHMARKS.md)

## 1. What changed

An island visit creates its presentation while terrain is loading. The tuning panel reuses that instance. The existing renderer, camera, streaming request, voxel generation, hybrid Transvoxel geometry, collision, brushes and water response keep their original roles. A style change updates shared parameters and restores the baseline material when requested. The Salish visual index 5 is independent of the Salish geographic generator numbers 1–4. No recipe, checkpoint schema, player pose or geographical algorithm changed. All digs and writes during verification use disposable test data.

The priority order was Painterly Hybrid 50%, Natural Pacific Northwest 30%, Detailed Voxel 15% and Cozy Storybook 5%. Salish takes broad color grouping from Painterly, cool stone and natural daylight from Natural, close geometric inclusions from Voxel and a small amount of warmth from Storybook. The renderer evaluates a dedicated treatment. The proportions have no runtime mixing function.

## 2. What the walker sees

![A low range over open water](salish/skyline.jpg)

The original opposite shores, satellite islets, principal summit and smaller ridges come from the playable landscape. The old sky had no mainland and the plane ended in a visibly different band of color at altitude. Salish adds a world-direction lookup in the sky and uses a shared angular falloff across the sea and lower sky. Foreground terrain continues to occlude the sky normally.

The independent island-derived profile has two atmospheric layers, centered on map east at 90° with a nominal 96° span. Typical detected elevations were around 1.3–1.6° and the largest detected summit was 2.72°. Its scale suggests a mainland tens of kilometers away. The shader uses angular size without a physical distance or additional terrain. F8 → Mainland visibility defaults to 0.8. Set it to 0 to hide both layers. Bearing, span, height, contrast, fading, hue, detail and separation remain adjustable. Use Reset style, Save or Export JSON in the same panel.

### Surfaces

* At the 158 and 845643 summits and 845306 stream bank, the new three-dimensional wash breaks up the long directional streaks. The old height projection, anisotropic brush coordinates and height-driven rock signal explain the change between matched renders. Physical grid seams and simplification remain visible in places.
* Damp grass stays green and dry slopes shift toward straw without saturating the whole scene. At walking height small chips are deliberately low contrast. Sand is warmer than the wet coastal strip. Wet deposits and distant soil still rely on approximate chart inputs.
* The 158 and 845571 excavations show the brown cover, ochre, clay and cooler stone. The blue disk at 845571 was the ocean at Y = 0. A local solid-perimeter check now reveals the floor in Salish. An opening at sea level through that perimeter prevents the exclusion. The test has limited range and cannot determine true underground connectivity.
* Offshore blue transitions to muted blue-green over the original shelf. The Salish highlight is smaller. Blue freshwater and greener shallow edges use existing depth and flow data. Stream splitting, geometry and simulation remain unchanged.

## 3. Visual evidence

The [six-style study](STAGE_04A1_VISUAL_COMPARISON.md) covers 28 matched views on 155, 158, 845305, 845306, 845310, 845530, 845571 and 845643. Local PNGs are under `benchmarks/salish/`. The [compass sheets](salish/158.jpg) include all eight bearings from the beach, bluff and summit on three islands. The [moving camera](salish/turn.jpg), [occlusion](salish/inland.jpg) and [FOV](salish/fov.jpg) checks use real render readback. The sampled profiles stayed aligned through a moving turn. All three western ocean sky strips were pixel-identical in grayscale with the mainland disabled or at its default bearing. All 28 Stage 4A camera records matched exactly. See the [procedures](STAGE_04A1_BENCHMARKS.md) for tolerances and limitations.

## 4. Performance and loading

The [full measurements](STAGE_04A1_BENCHMARKS.md) include test definitions and reproduction commands. On the Intel Core Ultra 7 155U with integrated Intel graphics, XWayland, Compatibility, 1600 × 900 Medium, Balanced on battery, the uninterrupted 30-minute traversal recorded the following results.

| Treatment | FPS | P50 ms | P95 ms | P99 ms | Peak incremental MiB |
|---|---:|---:|---:|---:|---:|
| Stage 4A Detailed Voxel | 59.98 | 16.654 | 17.861 | 18.563 | 170.6 |
| Salish | 59.98 | 16.673 | 17.835 | 18.567 | 169.9 |

Walking and sprinting peaked at 24.59 and 24.55 ms. Ascent took 117.33 s. The edit reached collision after 79.19 ms. The longest frame was a 203.92 ms developer relocation to Seasonal with 20,828 newly queued jobs. Stage 4A had a 202.83 ms interval at the same move. Four isolated replays with and without an edit peaked at 53–61 ms. The sustained outlier remains unexplained. The 16.67 ms P95 target remains open.

Matched camera sweeps gave 60.00 FPS synchronized and 275.87 uncapped for Salish, against 60.00 and 292.85 for Detailed Voxel in the same session. Mainland visibility added about 0.057 ms to the mean uncapped interval in the dedicated east-facing comparison. No extra draw calls were required. The profile contains 6 KiB of texels.

Prepared entry took 2.388 s on the sustained run and 3.280 s on an isolated cold launch. A 20-seed preview replay measured 2.209 s median and 3.357 s P95. All charts matched archived pixels. Warm style submission had a 0.293 ms median. Switching from Original to Salish for the first time in isolated cache directories took 1.488 s through drawing. This exceeds the previous 1.217 s first use. The normal path selects the style at entry. Cold manual comparisons can still stall. All 20 repeated visits released their presentation, used voxel bytes and pending jobs. Exit RSS was 417.3 MiB on visit 20.

## 5. Verification

The [art tests](../tests/art_study.gd) exercise defaults, factory reset, old and new preset schemas, seed reproduction, visibility, direction, span, material IDs, edit and restore, and 108 style changes at a fixed pose and FOV. The checks compare the plan height bytes, world metadata, original and current samples, suppression bits, freshwater, mesh count and manifest digest. The checkpoint reader verifies database bytes. The [legacy test](../tests/art_legacy.gd) also selects a nondefault graphics setting on each generator, saves to a disposable world, restores with the default presentation and exercises Ctrl+0–5.

* Headless smoke and settings restart, production test, Terrain Lab, plans, geology, hydrology, character and example recipes, island restart and verification passed. Four approach corridors completed 25/25.
* XWayland and native Wayland produced Compatibility renders and passed the art assertions. The native test used 840 × 470 logical and produced 1596 × 893. Graphical smoke, Production Terrain Test and Terrain Lab passed.
* The gallery verifies directional stability with pixel comparisons. A separate SDF fixture opens a path through an enclosed sea-level perimeter. The live 845571 capture asserts the enclosure is active. External preset file chooser interaction and extended manual input comfort were outside this automation.

## 6. Scope and recommendations

For Stage 4B, use both daylight plates to tune grass and soil at walking height, then check whether the same color pattern survives across the cover approximation and LODs. Give priority to soil contacts, grass-to-sand boundaries and moisture-driven shoreline variation. Keep physical material IDs intact and repeat the uncapped test before adding more fragment work.

For Stage 4C, retain the 845305 stepped summit, dotted joints, coarse beaches and faint grid creases as geometry references. Keep 158's twin channels and 845306's straight creek for later channel geometry correction. Hydrological work should address true connected water after edits, suppressed or distant freshwater and inland cuts beyond the local check. No Stage 4B material system, vegetation, world simulation, buildings or later gameplay work was added.
