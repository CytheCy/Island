# Island · Stage 4A field report

Four playable visual experiments share the existing Salish terrain. **Original Stage 3D remains the default.** The lab retains the active island, motion controller, collision, SDF edits, water batches and save identity while switching. No treatment was selected for production. Work stops before vegetation, construction, seasonal systems or water simulation.

[Gallery index](VISUAL_COMPARISON.md) · [Tuning guide](ART_STYLE_LAB.md) · [Presets](VISUAL_PRESETS.md) · [Measurements](STAGE_04A_BENCHMARKS.md)

## 1. Launch and compare

From the repository root run `./art.sh` with the existing Godot 4.8 stable Linux build and pinned Voxel Tools extension. Select **Generate New Island** or **Saved Islands**. The regular `./run.sh` launcher also offers **F8** during a Salish visit. Start with automatic seed **158** for a beach, damp meadow, lake, stream and summit in one visit.

* **Ctrl + 0–4** loads the corresponding built-in style and resets its adjustments. The HUD shows the active style. F4 brush numbers are still available without Ctrl.
* **M** toggles fixed Stage 3D lighting and complete artistic lighting. Compare at the same location before moving. **H** hides the overlay and crosshair.
* **F8** pauses walking and opens live controls for colour, sunlight, shadow, ambient light, haze, faceting, variation, scale, water and cost. Enter a name and choose **Save**. Use the saved dropdown to reload. Rename and Duplicate use the text field. Export JSON and Import JSON exchange validated values. Reset style restores factory values. Original Stage 3D restores the reference rendering.
* **[** and **]** visit deterministic views. **R** or Escape returns to the held walking position after local collision reloads. A camera move can change streamed blocks. A style change itself does not move the camera or viewer.
* The last built-in selection is a local lab preference. Ordinary visits outside the lab keep the original presentation. F5 remains the explicit world checkpoint control.

## 2. Artistic results

See [art direction](ART_DIRECTION.md), [land and excavation](MATERIAL_ARCHITECTURE.md) and [rendering](SHADER_ARCHITECTURE.md). The following judgments are visual assessments from game captures, camera sweeps and automated traversal. They are not a human comfort or accessibility study.

| Treatment | With common lighting | With complete lighting and atmosphere | Walking tradeoff |
|---|---|---|---|
| 0 · Original Stage 3D | Bright continuous grass, light sand and subdued grey rock | Warm gradient at the horizon and clear beach silhouette | Readable broad shapes. Few close distance cues. Colour on vertical cuts can lose the original soil layer |
| 1 · Natural Pacific Northwest | Strongest contrast between straw, damp turf and blue-grey rock | Cool distance and dark offshore water keep the coast distinct from inland greens | Easy to follow ridges. Shadowed damp ground can become quite dark and some dry areas look bare |
| 2 · Cozy Storybook | Softer grouped patches leave the slope easy to read | Honey and peach light make beach and open hills feel welcoming | Least distracting close detail. Pale ridges lose contrast toward the warm horizon and the rock can look like soil |
| 3 · Detailed Voxel | Readable chips expose scale and bring out inclusions on cuts and sand | More angular light and cooler slate retain a strong voxel identity | Good close motion cues. Bright chips compete with the shape of a cut and draw attention during fast turns |
| 4 · Painterly Hybrid | Broken streaks and colour washes follow the land and distinguish turf from grey stone | Warm light over cooler shadows gives legible overlapping hills | Broad shapes survive at distance. Some washes look stretched on sloping beaches and dark banks |

### Close work and walking

The first pass had a busy sky, overbright sand and high-contrast dots. Larger cloud groups and less frequent, softer shell and grass marks reduce that clutter. The ocean now breaks up the regular specular rows visible on the original beach. No tree, grass or pebble meshes were added. The fine patterns use fixed world coordinates with distance and footprint filtering. In the captured near-ground turn, the marks followed the ground. The smallest voxel setting looks denser and the largest produces conspicuous squares. The 12.5 cm base is an adjustable starting point. Very shallow angles, changing triangle topology and fast turns remain shimmer risks.

The shoreline reads through a wet strip and a shallow-to-deep ramp. The 845571 lake retains a blue surface against its bank, particularly in Natural and Detailed Voxel. The narrow 158 stream still splits into parallel ribbons over exposed sediment. Some creek edges read as wet grass at distance. Water depth, movement slowdown and the player's deep-water response are unchanged. Warm treatments can reduce separation between dry turf and sand, so retain collision and slope checks for movement.

### Material and geometry findings

* **158** shows the difference between a shading change and an actual cut. The grass, topsoil, subsoil, clay and stone appear in order where cover is deep. Stage 3D's grey steep-face tint obscures part of that sequence. The new shader preserves the ID blend and confines most sediment tinting to upward surfaces. The channel's twin trenches and some sharp deposit edges persist.
* **845305** still shows triangular shelves, dotted joints and regularly spaced bands even under identical lighting. Slope-dependent normal blending reduces thin triangle flashes. The shader varies rock tint without adding another periodic bedding stripe. Changing the underlying ledge field or simplification would change geometry.
* **845306** shows a less abrupt wetland tint and variation across sheltered slopes. The 8 m grade derivative, coarser physical deposits, distant normal changes and angular shoreline corners can still be seen. The ocean shelf follows the original plan and can disagree with an edit.
* **845571** shows visible facets along the lake and loss of shallow water against coarse distant ground. The excavation reaches the zero-height ocean plane, which shows through as a circular blue floor. Excavation does not simulate flooding. The 158 cut stays dry.
* **155, 845310, 845530 and 845643** extend the comparison to a quieter valley, dry hills, a harbor and high relief. Broad cover approximation reduces changes in distant material colour. It cannot repair LOD silhouettes, lost narrow channels, hard shoreline geometry or all faint grid creases. No viewing-distance reduction or added masking layer was used.

## 3. Captures and route

The [gallery index](VISUAL_COMPARISON.md) links both lighting series, seven thematic sheets and the native plate. All **28 views across eight seeds** have five complete and five material-only renders. The full-size local sources are `benchmarks/art/full-*.png` and `benchmarks/art/material-*.png` at 1600 × 900. The 15 `benchmarks/art/native-*.png` files are 2880 × 1800. The sheets live at `docs/art/*.jpg`. The labeled [motion comparison](../benchmarks/art/comparison.mp4) is 15 seconds, 360 frames, 1600 × 900. Source images and videos are in the ignored local benchmarks directory. The sheets and generation scripts are repository deliverables.

Early capture checks encountered work arriving after the first idle observation. The final pass requires a quiet interval, checks the camera and mesh count across switches, and fits the overview within the existing ocean plane. The window manager trimmed a requested 2880 × 1800 window to 2880 × 1681. The final pass used fullscreen. See `benchmarks/art/sheets-0-final.log` and `native-0-final.log` for positions and image sizes.

## 4. Runtime and loading

[Full measurements](STAGE_04A_BENCHMARKS.md) include all percentiles, draw and primitive counts, resolution, supply, memory definitions and reproductions. On the 155U with Intel MTL and Compatibility, each five-minute run on AC at Medium with VSync averaged 59.99–60.00 FPS. P95 was 17.75–18.04 ms. Dig-to-collision was 48.1–49.1 ms. Incremental memory ranged from 155.1 to 241.8 MiB. The five runs preceded the final ocean highlight and one-use loading refinements.

With the final presentation, the matched five-view sweeps on battery averaged **279.9 / 288.7 / 277.6 / 268.9 / 272.7 FPS uncapped** in style order. Draw and primitive counts matched by camera. The small differences and one original shoreline hitch limit the comparison. Detailed Voxel was used for the final uninterrupted 30 minutes because its uncapped throughput was lowest. It averaged 59.98 FPS with 16.65 / 17.86 / 18.56 ms P50 / P95 / P99. Peak incremental memory was 170.6 MiB. All 122 readings were Balanced and on battery. Ordinary walking peaked at 33.53 ms, sprinting at 28.11 ms. The longest frame was 202.83 ms during a developer relocation. The single edit changed collision after 81.6 ms. The 16.67 ms P95 budget remains open.

Switching through the styles 105 times showed a 0.335 ms warm median for renderer submission and 16.31 ms to the post-draw signal. A fresh cache produced a 1.217 s first-use delay. Driver compilation time was not independently observable. Twenty entries and exits released their render controllers, tasks and used voxel bytes. Last exit RSS was 438.0 MiB. The graph now consumes an already prepared refinement once. Two seed 158 byte comparisons saved 86–88 ms of preparation. Final seed 158 prepared startup took 2.090 s. The prior Stage 3D run took 3.185 s under different conditions.

The isolated 100-seed preview replay took **2.258 s median** and 3.768 s P95 on battery. The Stage 3D median on AC was 2.049 s. Cold preview remains slower in this measurement. Coastline planning averaged 1.178 s and final access checks averaged 0.249 s. All 100 charts matched their survey pixels and the nine example recipe files retained their checksums.

## 5. Spawn recovery

The old low shore path skipped local probes and could immediately advance to the next entry in the site array. The unmodified 158 test landed at (328, −1192) instead of (1376, 416) in XZ. The new gate waits for the same streaming checks and tests the actual landing surface, then radial candidates at 1, 2, 4, 8, 12, 18 and 24 m. It checks floor height and normal, local meshing, capsule clearance, solid occupancy and freshwater at requested starts. A valid saved pose retains its rotations. If the site cannot be used or loading times out, the player stays gated and can retry, consent to another location with the distance shown, or leave. The original stored site index stays unchanged.

The 158 replay landed at (1376, 416) and completed all 25 approach waypoints. Seeds 155, 845530 and 845643 also reached 25/25 from their intended horizontal starts. A forced open-ocean request tested the failure panel and explicit retry. All 20 graphical entries checked a dry, supported spawn within the local bound. This does not establish that every possible plan or edited landing has safe ground.

## 6. Verification and next-stage questions

The lab test checks switching with a real dig, current and original material samples, camera pose and FOV, mesh count, water mask and sample, checkpoint digest, preset validation and restoration, reference lighting, tuning reset, held-camera return and alternative landing. The additional legacy test creates and restores each Salish version, invokes F8 and Ctrl shortcuts and checks the original material, metadata and manifest. It uses disposable fixtures. No personal checkpoint was opened.

```bash
./tests/art.sh check 0 --headless
./tests/art.sh check 0
./tests/art.sh check 0 --display-driver wayland --resolution 840x470
./tests/art.sh legacy 0 --headless
./islands.sh corridors --headless --fixed-fps 60
```

| Verification | Result |
|---|---|
| Art checks | Passed headless, XWayland and native Wayland. The graphical runs exercised the actual Compatibility shaders. The separate restore check passed on all four Salish versions. |
| Existing headless suites | `./test.sh`, `./production.sh test`, `./test-lab.sh`, island plans, geology, hydrology and `./tests/character.sh` passed, including legacy map digests and recipe round trips. |
| Island gameplay | `./islands.sh restart` wrote and reopened all four versions. Island verification passed headless and on both display backends. All four corridor tests completed. |
| Existing graphics | `./test.sh --graphics`, `./production.sh graphics`, `./test-lab.sh --graphics`, freshwater bank edits, character travel and `./benchmark.sh` completed successfully. Travel recorded 155 active transition masks. |

The local test records are in `benchmarks/art/`. See `newchecks.log`, `check-0-x11.log`, `check-0-wayland.log`, `regressions.log`, `corridors.log`, `graphical.log`, `headless-status.log` and `final-status.log`. Preset checks exercise the reader, writer and controls programmatically. The external file chooser was not driven end to end.

For Stage 4B, preserve the comparison set until the player chooses a direction. Compare sediment contact width against actual excavation first. Evaluate an independent cross-LOD surface signal for distant exposed ground. Measure the first visible shader use and the large relocation bursts before spending the observed throughput on additional content. Review the thin-water and ocean-plane cases with geometry and hydrology owners. These are recommendations only.
