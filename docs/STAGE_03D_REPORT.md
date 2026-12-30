# Island · Stage 3D completion report

[50-island atlas](character/atlas.jpg) · [12 rendered islands](character/overviews.jpg) · [Survey data](character/survey.csv) · [Benchmarks](STAGE_03D_BENCHMARKS.md) · [Controls](GENERATION_CONTROLS.md)

## 1. New island workflow

Start with `./run.sh` and **Generate New Island**. Enter a seed, inspect the relief chart and select a gold start. Choose Compare to return to earlier candidates. Save recipe keeps a favorite without entering the game. Start exploration builds the streamed world. F4 edits, F5 saves, F6 travels, F9 restores and Home returns to shore.

Salish v4 retains Godot 4.8 stable, the pinned Voxel Tools extension, Compatibility, native editable SDF, Transvoxel, hybrid rendering and clipbox streaming. The finest sampling is 0.5 m. The 4,096 m square spans −96 to +224 m with sea level zero. No dense full-world volume is allocated. Cedar Cove, Terrain Lab, Production Terrain Test and the player controller retain their previous behavior.

## 2. Island character

[Continuous character](ISLAND_CHARACTER.md) combines common maritime, geological, upland, climate, countryside and supply biases with independent local draws. The displayed labels summarize a result. They never select a fixed layout. The controls still admit strongly conflicting requests, including high relief beside sheltered, open farmland.

## 3. Regional variation

[Geological provinces](REGIONAL_GEOGRAPHY.md) vary resistance, roughness, cover, moisture and the extent of lowland benches. The coast has additional control over spine, taper, bend, inlet reach, exposure and shelter. The selected mountain can sit toward the sea or deep inland. Warping, ridge scale and secondary uplift vary across islands. The 8 m planning queries remain available before any terrain is streamed.

## 4. Controls and maps

The [34 controls](GENERATION_CONTROLS.md) are grouped under the domain tabs. The default map shows shaded relief, shallow shelves, geological exposure and freshwater. Specialized layers include contours, moisture, water, slope, regional hardness, farm potential, settlement, access and landings. The 3D option uses a simplified orthographic chart surface, rotation, zoom and reset. Compare retains up to eight plans with compressed inactive water fields. Only the selected visit creates a playable world.

## 5. Lock behavior

[Locks](GENERATION_LOCKS.md) preserve domain seeds and selected inputs during randomization. Changing the coast can move a mountain or lake even with the same downstream keys. Reroll water to recompute supply and erosion with fixed coast and uplift. Changing unlocked geology preserves the first-pass shape. Random island explicitly clears all locks. Manual editing remains available.

## 6. Favorites and reproducibility

[Format 1 recipes](GENERATION_RECIPES.md) store name, keys, resolved fractions, locks, landing, summary, thumbnail and chart digest. The library supports save, rename, duplicate, load and JSON import and export. Regeneration checks chart identity. Unknown versions are rejected. The writer and reader test compares the raw height bytes and all sparse water quads across separate processes. The supported reproducibility scope is this engine and platform.

## 7. Survey and repetition

The [504-plan survey](ISLAND_DIVERSITY_SURVEY.md) covers all 140 preceding keys, 210 further defaults, 100 held-out keys and 54 extreme or unusual cases. Every sampled plan passed land area, component, vertical, margin, drainage and planned landing checks. Actual spawn checks require the live scene. No unrelated replacement seeds were used.

Land ranged from 4.571 to 5.416 km² and the principal share stayed above 97%. The 126,756 normalized silhouette pairs averaged 0.5215 overlap, with a 0.7888 maximum. The atlas shows both compact and very divided forms. The average overlap is similar to the Stage 3A survey. A lobed spine and a single main uplift still recur. High-frequency detail and different exploration experiences are poorly represented by overlap alone.

## 8. Freshwater diversity

Among 450 automatic configurations, 47 had a lake of at least one hectare, 282 had flowing water, 416 had retained basins and 31 had no mapped freshwater. Mean water coverage was 8,485 m². The 100 held-out seeds had ten hectare lakes. The maximum individual lake was 4.4544 ha on [845571](character/salish-845571.json). Water coverage includes both streams and basins. No inland gaps or uphill changes over 25 mm appeared in 90,736 wet center probes across all groups.

## 9. Lakes and wetlands

A bounded local search crosses internal saddles and accepts water below the natural escape height only where depth and contributing area support it. Pond quota, retention and lake potential are separate. Minor surface filtering influences the initial erosion supply only. Final routing uses the eroded heights. A secondary branch can meet an existing wet trunk. Channel edges, steep drops and the final sea segment are less certain than the tested centers.

The default wetland mean reached 2.50% outside basin cells, with a median of 0.232%. A four-connected patch of at least a hectare outside mapped freshwater occurred on 115 islands. The very wet tail includes terrain classified more broadly than the art may eventually support. A marsh score is a soil and topography estimate. Walking through saturated ground alone does not trigger immersion.

## 10. Coastal development opportunities

On the original 140 keys the earlier coastal hectare screen rose from 37 to 61. The more flexible terrace screen found 121. Across all 450 defaults, 211 had the full hectare and 386 had a possible connected waterfront community. This exceeds the soft 70% goal for the terrace definition. The two measures answer different questions. The latter permits several nearby terraces connected through gentle land farther inland. It does not establish a buildable town.

## 11. Harbor and settlement accessibility

[Placement criteria](PLACEMENT_SUITABILITY.md) cover navigable-water proxies, shelter, depth, channel and flood exclusion, grade, cover and a 224 m connected search. The route tree links potential village, farm, orchard, scenic, remote and landing sites to the primary harbor. Class, length, cumulative elevation change and possible crossing cells support future evaluation. Across defaults, 413 had a hectare farm candidate. The primary tree reached the exact summit on 382 of 450 regional maps. A simple class flood cannot establish vehicle turning clearance, bridge feasibility or a continuous collision-safe path.

Three tested tier 1 approaches from a harbor to a farm or village followed all 25 initial waypoints under live collision. On 158 the live spawn check rejected the planned start and moved the player 1,919 m. Starting one grid step farther along the route, the player reached all 24 remaining waypoints. This leaves the initial connection unverified. The [corridor probes](PLACEMENT_SUITABILITY.md#field-checks) cover the first 192 m of each route. No full-length connection to a settlement or farm is certified.

## 12. Summit investigation

The old 158 replay stalled near (−462.49, 129.42, 250.73), within about 2 m of the earlier observation. The controller reported a 52.19° slide contact, above its 49° floor limit. A local surface query read 22.83° and the neighborhood was meshed. The contact, nominal slope and actual capsule position differ. A local face and waypoint steering are supported explanations. There was no evidence for a missing collision region in that replay. One jump completed all 39 waypoints.

The eight-island v4 test first tried the direct plan. Five finished without jumping. A second pass tested an optional more conservative crest approach with native probes and actual capsule movement. Distances below are from the planned endpoint to the regional summit. Fixed-step runs test physics, not frame pacing.

| Seed | Second approach |
|---|---|
| 155 | Summit, 98/98, no jumps |
| 156 | Crest 22.7 m away, 29/29, no jumps |
| 157 | Blocked at 13/23 after one jump request |
| 158 | Summit, 73/73, no jumps |
| 159 | Summit, 35/35, five jump requests |
| 160 | Crest 48.7 m away, 34/34, no jumps |
| 161 | Summit, 64/64, no jumps |
| 162 | Crest 24.1 m away, 51/51, no jumps |

For 159 the earlier direct attempt stopped at 22/35. Streaming and steering can change the precise collision encounter. The eight cases cannot estimate overall walking success. The real-time 158 route reached the summit at 117.35 s, with no jump or stationary trigger. The harness now checks sub-meter displacement over 0.85 s, tries a detour and bounded jump requests, and abandons a waypoint after eight seconds without meaningful progress.

## 13. Artifact review

* The coastline sign grid, chamfer distances, interpolation and coarse Transvoxel spacing leave angular shore edges. V4 adds a short coastal stencil and tighter hybrid simplification. The 16 m last gameplay level and 32 m overview can still flatten or cut thin features.
* Clamping low floors made flat steps. A soft lower envelope preserves more valley relief. Refinement still changes derivative at grid boundaries and a faint shading grid remains visible in close and oblique views.
* Repeated joint phase and the triangular recess contributed to patterned cliff faces. V4 varies the phase and rounds the recess. Similar bedding stripes and triangular coarse silhouettes remain, especially on 845305.
* The material contact is sampled on a coarser deposit grid. Slightly wider seasonal coverage and reduced tint contrast help, but sharp sediment patches persist. The 2 m water lattice and diagonal faces remain visible on steep reaches. Some tributaries form nearly parallel trenches, especially on 158.
* The old 240 m distance cutoff hid whole batches. A 640 m cutoff extends visibility. Coarse terrain can still occlude a shallow creek and complete overviews do not show all water. The edited-water support mask still suppresses affected quads locally without simulating new drainage.

## 14. Visual galleries

The [atlas and thematic galleries](ISLAND_DIVERSITY_SURVEY.md#reproduce-interesting-islands) are under `docs/character/`. The following sheets contain 135 actual Compatibility captures. They include overviews, ground views, mountain and ridge, valley, harbor, beach, rocky and outer coastal views, and available freshwater and wetland candidates. Open the individual sheets at full size. The original 1600 × 900 JPEGs are in `benchmarks/isle-<seed>-field-*.jpg` and `benchmarks/isle-<seed>-whole.jpg`.

| Seeds with automatic inputs | Inspection focus |
|---|---|
| [155](character/scene-155.jpg), [157](character/scene-157.jpg), [158](character/scene-158.jpg) | Lake edges, linked water, rock seams and peaks |
| [160](character/scene-160.jpg), [162](character/scene-162.jpg) | Dry coasts, exposed shoulders and beach transitions |
| [845301](character/scene-845301.jpg), [845302](character/scene-845302.jpg) | Moist lowlands and contrasting steep shore |
| [845303](character/scene-845303.jpg), [845304](character/scene-845304.jpg) | Folded country, valleys and smaller retained water |
| [845305](character/scene-845305.jpg), [845306](character/scene-845306.jpg), [845307](character/scene-845307.jpg) | Cliff banding, marsh-rich countryside and elongated bays |

The overview temporarily widens the view request to 2,048 m and reduces fog. The developer camera uses planned targets. A peripheral point can be a broad shoulder, and a wetland maximum can be a small damp patch. The first gallery process ended early after three islands. The remaining nine were captured in a separate run. Visual inspection found clipped island tips in the first overview set. A higher 3,360 m camera with a 72° field of view captured the [twelve final overviews](character/overviews.jpg). The updated sheets show the full outlines.

## 15. Frame stalls

The [event trace](STAGE_03D_BENCHMARKS.md#frame-attribution) separates ordinary movement from scripted moves, editing and flight. The worst ordinary walk interval was 34.638 ms. Sprint peaked at 34.942 ms, with a net increase of five meshes and 40 meshing jobs outstanding. A bluff relocation shed 21,183 data blocks in a 34.861 ms interval. The worst interval overall was 41.879 ms during flight with no outstanding tasks. The trace gives no single explanation for all 15 intervals above 32 ms. The old 185.38 ms event lacks comparable records and remains unattributed.

Scene integration, initial water submission, edit invalidation, subsequent collision observations, save and restore all have separate measurements. Chart work stays on a cancellable worker, unchanged coastlines can reuse the earlier proposal and the 3D chart redraws on interaction. Switching to another cached chart still reconstructs the compressed water fields synchronously. The counters do not isolate native worker completion, driver submission or allocator pauses.

## 16. Memory stability

The uninterrupted run peaked at 439.86 MiB process memory, 189.3 MiB above the preplan reading, below the 1 GiB incremental target. No outstanding tasks or used voxel bytes remained at teardown. A separate sequence of 20 new islands plus 20 restores ended at 323.01 MiB RSS versus 187.55 MiB initially. It retained 10.9 MiB of voxel pool capacity. Most of the early rise flattened but a larger final plan increased residency again. Graphics driver caching, allocator retention and untracked growth cannot be separated from these samples.

## 17. Performance comparison

Intel Core Ultra 7 155U with integrated Intel graphics, Compatibility, 1600 × 900 Medium, VSync, AC and Balanced. All 122 power readings during the final test confirm those supply and profile settings.

| Measurement | Stage 3C | Stage 3D |
|---|---:|---:|
| Average FPS | 59.90 | 59.99 |
| P50 ms | 16.66 | 16.65 |
| P95 ms | 18.46 | 17.89 |
| P99 ms | 19.67 | 18.67 |
| Maximum ms | 185.38 | 41.88 |
| Incremental peak MiB | 181.8 | 189.3 |
| Prepared load s on seed 158 | 2.05 | 3.185 |
| Matched median preview s | 1.608 | 2.049 |

The 30-minute test measured 107,983 intervals, including 24 minutes on the ground and six in flight. The 16.67 ms P95 target remains unmet. The median preview rose by 441 ms, with 54 of 100 taking over two seconds. Coast generation averaged 1,098 ms, the final access pass 229 ms and chart drawing 108 ms. The prepared startup also regressed. The separate unsynced test measured a 0.51 ms mean difference with water batches visible on 155. Terrain and workload differ between versions. See [phase distributions, save timings and limitations](STAGE_03D_BENCHMARKS.md).

## 18. Regression results

* Cedar Cove smoke and settings, the three Terrain Lab prototypes and both production checks passed headless and graphically. The separate rendering benchmark completed. The Cedar Cove graphical run recompiled one cached shader.
* The Terrain Lab camera discrepancy did not recur. Three graphical pose comparisons had identical pitch and yaw differences around 1.5 × 10⁻⁸ rad. A mouse event at capture or restore remains a possible cause without evidence from a failing run. Neither the controller nor the comparison tolerance was changed for this issue.
* The original planning, geology and hydrology suites, v4 character and domain tests, archive checks, fresh-process recipe playback, 504-plan survey and 103 chart replays passed. The [validation guide](GEOGRAPHICAL_VALIDATION.md) lists the commands. The 20 repeated visits and 30-minute test drained the native queues.
* Failure cases included a prototype typing error, an early basin check that required a true lower exit and interrupted survey and gallery batches. The type was fixed and the v4 basin search now records the saddle separately from the escape cell. Missing keys and views were rerun. The accessibility failures in sections 11 and 12 remain meaningful even when the harness exits successfully.
* Final XWayland and native Wayland integration passed. The tests selected and revisited previews, checked exact lock values, saved, renamed and copied recipes, rejected a chart mismatch before publication and closed during an active preview. Cancellation took 93.59 and 33.18 ms respectively in the last desktop samples. The integration test exercises JSON operations directly. It does not drive an external desktop file chooser.
* Headless verification passed on rerun. The preceding game run had printed its pass and teardown markers, but editing the shell launcher while it was running caused a quoting error at exit. The launcher passed a syntax check and the complete command then exited successfully. The archived recipe examples all reproduced both the selected primary site and the expected chart.
* The v3 bank test verified water edits and recovery from deep water. The v3 and v4 travel tests checked 141 and 155 nonzero active transition masks against their recomputed values on 155. These were additional smoke checks with some separate headless work in progress. The timing comparison uses the uninterrupted test.

## 19. Saved worlds

The [checkpoint format](TERRAIN_SAVE_FORMAT.md) stores the version, key, domain keys, resolved inputs, accepted geography, title and chosen site. Each visit gets a separate island ID. The original SQLite slot publication, pose and edit restoration remain in place. The v3 and v4 water mask is part of the manifest. Recipes have their own storage and never copy an island ID.

Three independent v4 worlds used seed 155. One used automatic settings, one geology key −44, one water key 158. They shared the land mask, had distinct IDs and restored their own metadata and water quads. The excavation and material stroke in the first were absent from both alternatives. Returning to the first restored the saved position and both rotations.

A fresh process restored fixtures written in another process for v1, v2 and v3 at 155 and v4 at 159. Each checked metadata, pose and edited samples. The two water versions restored 16 suppressed quads each. Archived December 23 map data for 845301 also matched byte-for-byte digests for all three legacy generators. Historical SQLite databases were unavailable in the repository. The save fixtures were newly written by the version-specific paths. These checks used isolated data homes. No personal saves were tested or migrated.

## 20. Remaining limitations

1. Some islands still share a lobed outline and a single dominant mountain. Retry relaxation can dilute ambitious shape choices. A wider range of coast proportions needs tests that respect the same map margin and land area.
2. The drainage model estimates local supply and a spill bound. No dynamic water redistribution occurs after edits. The wetland score can spread over too much low ground. Steep faces and sparse seasonal sediment remain visible in places.
3. The harbor and route layers are planning screens. Their small samples cannot certify navigability, clearances or year-round access. A selected start can move if the live ground fails validation. Some summit approaches require jumps or fail.
4. The 16 m interactive relief omits local collision and edited geometry. The game still shows coarse shoreline corners, hard cover transitions, grid shading and discontinuous shallow water at distance. See sections 12–14 for examples.
5. The P95 frame budget, preview speed and load times remain open performance issues. Single-session memory readings cannot resolve small leaks or establish GPU headroom. Editing throughput with large databases, multi-hour graphical session retention, portable replay across engine revisions and exhaustive file-dialog interaction were outside the completed tests.

## 21. Recommendation for Stage 4

Keep these generator versions and save dispatch fixed. Establish matched viewpoints on 158, 845305, 845306 and 845571 for bedrock seams, exposed faces, marsh boundaries and freshwater edges. Compare one material change at a time against the same unedited chart, excavated section, moving camera and LOD crossings. Measure the 155U frame distribution and pool growth after each change. Prioritize sediment transitions and stable distant shading. Investigate cold plan and graph integration cost before adding more main-thread work.

Stage 3D ends at geography, tools and validation. No detailed material set, vegetation, farming, transport construction, buildings, inhabitants or economy was added.
