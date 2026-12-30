# Island · Stage 3C

New visits use Salish v3. Generate by seed, open **Advanced tendencies → Water** for six controls and a separate seed, or restore an older island through **Saved Islands**. The worker builds the entire drainage model before entry. F6 includes located freshwater features. Home returns to shore. Save explicitly with F5.

[Map atlas](hydrology/atlas.jpg) · [Six matched pairs](hydrology/pairs.jpg) · [Survey CSV](hydrology/survey.csv) · [Reproduction and measurements](STAGE_03C_BENCHMARKS.md)

## Geography and water

The [generator](HYDROLOGY.md) retains Stage 3B uplift, coast acceptance, anchor, settlement candidates and geological inputs. Two [D8 passes](DRAINAGE.md) surround one [bounded erosion pass](EROSION.md). Estimate regional rainfall and shelter, identify terminal catchments, retain a limited set of supplied hollows below their first local saddle, then select likely creeks. [Water and bed refinement](FRESHWATER.md) modifies the editable native SDF and adds shallow moving freshwater, seasonal cuts, clay bottoms, rocky reaches and gravel. [Soil moisture](SOIL_MOISTURE.md), [wetlands](WETLANDS.md) and [unloaded-region queries](HYDROLOGICAL_QUERIES.md) support future placement work. No vegetation or construction runs.

The survey uses all 120 Stage 3B keys 845301–845420 and 20 additional consecutive keys through 845440. The offline comparison checked all paired 8 m masks, offshore and near-coastal heights through 44 m, and summit maxima. All matched within 1 mm for maxima and exactly for the masks and protected heights. These checks precede local stream cuts. Ground above sea includes inland freshwater footprints. Dry area subtracts the 2 m wet-vertex coverage estimate. Ocean area is the remainder of the 4,096 m square outside the land mask. Individual shores can shift at the voxel or mesh scale.

| Per island | Minimum | Mean | Maximum |
|---|---:|---:|---:|
| Land footprint km² | 4.679 | 5.011 | 5.321 |
| Dry km² | 4.669 | 5.006 | 5.320 |
| Ocean km² | 11.456 | 11.766 | 12.099 |
| Principal land % | 97.09 | 99.23 | 100 |
| Summit m | 103.59 | 144.63 | 192.40 |
| Terminal catchments | 3043 | 3996 | 4986 |
| Closed sinks | 528 | 935 | 1555 |
| Flowing stems | 0 | 1.01 | 3 |
| Seasonal beds | 2 | 5.64 | 10 |
| Retained basins | 0 | 3.21 | 6 |
| Freshwater m² | 0 | 4863 | 14292 |
| Wetland % outside basin cells | 0 | 0.086 | 0.944 |
| Mean soil moisture | 0.184 | 0.406 | 0.634 |
| Total channel length m | 308 | 1183 | 2589 |

All cells reached a terminal through the topological traversal. The survey found no invalid receiver, conservation failure or illegal selected endpoint. It sampled 12,344 inland flowing center points at quarter steps. There were zero dry samples and zero rises over 2.5 cm. This excludes the final ocean segment, sub-grid bends, rendered edges and edits. An earlier pass found gaps where pond and stream IDs shared one quad. Sharing vertex depths across that join fixed the measured failures.

* 81 islands have flowing stems, 128 have retained water and seven have neither. None exceeded the one-hectare lake classification. 45 have at least one steep rocky cascade step, 183 steps in total. These are potential small falls along a sloping ribbon. There is no verified free-falling sheet.
* 845333 has the largest freshwater footprint, under 0.31% of land. 845370 has 56.9% of land below 0.2 moisture. Mean moisture peaks on 845384. 845435 has the most saturated ground. Only 102 islands have any wetland at the survey threshold. The approach favors small pockets and comparatively dry meadows. Extensive marshes remain rare.
* 845423 and 845316 span the channel-length range. The routing is highly fragmented by v2 microrelief and individual shore exits. Counts include very small hollows. Selected stems can share similar headwater geometry. The visual system does not draw every contributing tributary. There is no formal landscape realism or repetition classifier.

## Usable ground

Screen principal land below 12°, over 40 m inland, cover over 1.2 m, wetness below 128/255 and at least 16 m from mapped freshwater and stream centers. Require a full three-by-three neighborhood before measuring four-connected areas. Mean usable area is 62.91 ha. On the matching 120 keys, 107 retain a 1 ha farm candidate below 8° and 45 m elevation, compared with 105 in Stage 3B. Erosion and soil changes can offset exclusions. These are footprint screens.

Across 140 islands, 124 have a farm candidate, 140 a hectare of potential pasture below 60 m and 133 a quarter hectare vegetable site on farm ground with intermediate moisture. 125 have a hectare orchard below 75 m with cover above 2 m and moisture below 160/255. All have 0.1–1 ha rural patches. 101 have a two-hectare village patch with a five-by-five check below 10°. Just 37 have a hectare coastal patch within 120 m.

The original 1,804 harbor records remain available. 1,746 pass regional landing screening for gradient, flood risk and channel clearance. Each island retains at least five screened starts. Shelter, depth and water access come from Stage 3B. These tests do not establish a continuous dry route from a harbor to a village or prove vessel clearance.

The [gallery run](STAGE_03C_BENCHMARKS.md) additionally sampled original LOD0 elevation and local slope at every proposed landing and original depth at each candidate water center on seeds 155–162. All 85 had elevation above 1 m, slope below 0.42 rad, water depth above 3.5 m and regional flood score below 0.6. This separate native screen uses different thresholds from the full survey.

## Gallery and inspection

Each sheet uses actual Compatibility game captures. The developer camera follows planned sites with the viewer nearby. A wetland maximum on a dry seed may be relatively dry. A source can overlap its first steep drop. The full-size images remain under `benchmarks/isle-<seed>-hydro-<label>.jpg`.

| Seed | Inspection focus |
|---|---|
| [155](hydrology/scene-155.jpg) | Retained pond and dry bed |
| [156](hydrology/scene-156.jpg) | Mountain creek, grade break and pond |
| [157](hydrology/scene-157.jpg) | Hillside source and gentler valley reach |
| [158](hydrology/scene-158.jpg) | Moist island, rocky cascade, wet lowland and outlet |
| [159](hydrology/scene-159.jpg) | Lowland stream and meadow |
| [160](hydrology/scene-160.jpg) | Moist slopes, sediment and coastal stream |
| [161](hydrology/scene-161.jpg) | Dry slopes around retained water |
| [162](hydrology/scene-162.jpg) | Seasonal drainage only, weathered ridge and lowland |

Early channels showed broad pale stripes and abrupt corners. Narrowing the deposit mask, varying its contact with the joint field, softening turns and constraining wetted centers improved those views. Some dry beds still look patchy, some banks show hard sediment boundaries and steep water can look faceted. Coarse LOD can obscure a stream near its mouth or inlet. Grid shading remains faintly visible on low-angle slopes. Refining linear midpoints alone cannot remove inherited slope breaks. Distant angular coasts and terracing remain visible at coarse sampling. No new shoreline noise was added because it would change the protected silhouette.

## Editing and player behavior

A 2 m bed lattice drives the graph and batched water meshes. The original plan stays independent of current terrain. Each stroke checks only local support and rebuilds affected tiles. Changed support suppresses water. Undo can restore it. A dry gap is possible. Dams do not back up water, a shoreline cut does not drain a lake, and new excavations, tunnels and alternate outlets do not flood or reroute the watershed. See [limitations](FRESHWATER.md).

Cross-process testing wrote and read new v1, v2 and v3 fixtures. On seed 155 a pond bottom sampled as clay. Digging changed terrain and suppressed 16 quads, all restored in the reader process. Edited positions and material probes also survived eviction. The normal catalog tests alternated v3 and v2 visits with separate save IDs, restored poses and checked user edits. No personal saves were loaded.

The bank integration route exercised cuts and undo at a flowing creek, seasonal bed, wet ground, cascade, coastal outlet and pond margin. It also tested adding solid terrain and restoring the visible creek through undo. The player registered wet feet at the creek, cascade, outlet and pond. Neither the dry channel nor the wetland suitability maximum caused false immersion. Deep entry returned to the first landing. The camera submersion flag was tested with a synthetic pose because normal deep recovery triggers before the camera dives. There is no water collider, swimming or persistent weather state.

## Performance and regression results

The [measurement record](STAGE_03C_BENCHMARKS.md) covers separate generation phases, water rendering, checkpoint overhead, a short route and the full 1,800 s trial. Against Stage 3B the median matched preview rose from 1.10 to 1.61 s and prepared startup from 1.74 to 2.05 s. Mean complete plan allocation was 20.17 MiB. Peak incremental process memory rose from 132.7 to 181.8 MiB. The 1 GiB terrain ceiling held. The 64 MiB hydrology-only goal remains an estimate because native copies and retained allocations overlap.

The final 30-minute run on the 155U with Intel integrated graphics, 1600 × 900 Medium, Compatibility and VSync completed at 59.90 FPS versus 59.98. P50/P95/P99 were 16.66/18.46/19.67 ms versus 16.66/18.29/19.25 ms. The worst frame was 185.38 ms. P95 missed the 16.67 ms target. The power logger recorded AC and balanced for 17 minutes and ended before the final phase. The game process continued uninterrupted.

The sample includes 7.34 km of ground movement, 1,111 process frames of wet-foot exposure, ten planned site moves and six minutes of long-distance elevated streaming. The no-jump ascent stalled for at least 200 seconds near 129 m elevation. The timed route resumed when steering changed. A separate controller replay using two jumps reached all 39 planned waypoints. All 279 airborne physics ticks in the timed run had underlying ray support. No missing mesh or confirmed fall-through was observed. This is a single route, including a stationary interval.

Two Stage 3B fixed-step replays found predominantly downhill motion on surfaces steeper than the controller floor limit. Neither reported unmeshed ground. Three initial ray misses did not recur. The older airborne intervals remain partly unresolved. See [diagnostic results](STAGE_03C_BENCHMARKS.md#stage-3b-airborne-investigation).

| Check | Outcome |
|---|---|
| Stage 3A plans, Stage 3B geology | Passed, including seed extremes and legacy native graph checks |
| Hydrology unit and 140-plan survey | Passed regeneration, independent overrides, coast and summit checks, routing, basin levels, erosion bounds, chart, cancellation, archive round trip and weak-reference release |
| Headless, XWayland and native Wayland integration | Passed history, cancellation, separate save IDs, changed collision and restore, scene release, queue and voxel-pool cleanup |
| Three-version cross-process fixtures | Passed in writer and reader, including evicted edits and v3 hidden water |
| Freshwater brushes and crossings | First pond undo rejected by player safety check. Passed after moving the test start farther back |
| Cedar Cove and settings | Headless and graphical passed. All three unsynced renderer runs completed |
| Terrain Lab | Headless passed. First graphics run reported camera rotation mismatch on blocky restore. Unchanged full repeat passed. Cause unresolved |
| Production Terrain Test | Headless and graphics passed in both processes |
| Long traversal | Completed. Pacing, no-jump approach and incomplete power telemetry are limitations |

## Recommendations for Stage 3D

1. Validate future placement footprints against live support, channel setbacks and edited water state. Keep the unopened v1 and v2 base fields independent of any later generator.
2. Inspect more tiny wetland margins, potential lake seeds, diagonal tributary joins and fine coastal banks before relying on them for environmental placement. Check local slopes along candidate routes with the actual capsule.
3. Correlate frame outliers with relocations and integration work. Repeat the matched route with longer allocation traces, edited islands and continuous power logging.

Development stops at Stage 3C. No later-stage placement, vegetation, agriculture, roads, structures or simulation systems were added.
