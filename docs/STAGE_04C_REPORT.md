# Island · Stage 4C field report

Open [845305 before and after](rocks/headland.jpg) first. The upper headland shows the change most clearly. The slope now carries broad, uneven stone faces and intermittent groups of blocks. Lower down, one long undercut remains conspicuous. The ordinary grass ridge in the last row has changed very little.

## 1 · Development computer

The local computer is the reference ASUS Zenbook S 13 UX5304MA. It has an Intel Core Ultra 7 155U with 12 cores and 14 logical processors, 30 GiB RAM and integrated Intel MTL graphics. The OS is Fedora 45 KDE Plasma on Wayland, kernel 7.3.11-300.fc45.x86_64. The panel is 2880 × 1800 at 60 Hz and 190% desktop scale. Godot 4.8.stable.official.6b1d9928d used the pinned Voxel Tools 1.7x extension and Compatibility, OpenGL 4.6 on Mesa 26.3.2 through XWayland. The working checkout began at `3db3363`. No new runtime dependency was introduced.

## 2 · Diagnosis

[The diagnosis](GEOLOGICAL_CORRECTIONS.md) traces the regular staircase to a height-dependent oscillation and the dotted joints to narrow, repeating troughs in v4. The original half-meter samples already contain the defect. Ground debris, mesh optimization and normal controls can all be disabled without removing it. Sunlight makes the discontinuities easier to see. Collision agreed closely with the sampled columns on the tested transect. Coarser geometry introduces additional facets.

## 3 · Mountain geometry

The v5 field combines a broad fold, elongated ribs, displaced grain, asymmetric crowns, interrupted grooves and a local dipping recess. It thins soil over raised stone and attenuates detail near water, selected landing sites and the mapped approach. It uses native graph nodes on the existing half-meter lattice. The Transvoxel implementation, six clipbox levels and editing path remain in place.

The table counts centered differences above the diagnostic threshold in 35³ buffers at each seed’s **Cliff** anchor. It measures local abruptness. It does not score beauty or identify every type of repetition.

| Seed | v4 LOD0 | v5 LOD0 |
|---|---:|---:|
| 845305 | 217 / 2,030 | 73 / 2,046 |
| 845310 | 247 / 1,925 | 87 / 1,768 |
| 158 | 228 / 2,024 | 3 / 1,924 |
| 845306 | 252 / 1,958 | 15 / 2,004 |
| 845643 | 212 / 1,922 | 0 / 1,996 |
| 845571 | 298 / 1,954 | 0 / 1,922 |

Together these went from 12.31% to 1.53%. The LOD1 counts went from 1,404 to 591. At LOD2 they were 1,444 and 1,411. At LOD3 the count increased from 1,448 to 1,549. The larger footprint and sample spacing include macro relief. The near-field improvement cannot be extrapolated to distant cliffs.

## 4 · Generator dispatch

V5 is required because the same unedited cell can now have a different density and material. It completes the v4 planner before changing the version tag. New charts use v5. Saved islands dispatch to v1 through v5. A v4 recipe stays v4. Coast, geology, water and character keys and 34 controls remain separate. The native rock fields and slot random streams have independent [seed derivations](SEED_ARCHITECTURE.md). The shared stone finish can change on earlier islands. Earlier islands receive no new solid obstacles.

## 5 · Formations

[Formation ownership](ROCK_FORMATIONS.md) separates editable glacial shoulders, fractured flanks, exposed bedrock, coastal shelves, points and overhangs from independently supported loose rock. Regional resistance and strike influence the native shape. Grade, fold and shallow soil influence how much rock breaks through. Much of the countryside remains rounded. A scan of steep low coastal patches found 1,332 columns on 158, 4,045 on 845305 and 267 on 845310 with at least five consecutive half-meter air samples between solids. These are candidate undercuts, including very narrow ones.

## 6 · Rock library

The [library](BOULDER_GENERATION.md) has eleven families, ten independently generated forms each and three mesh levels, giving 110 designs and 330 geometry keys. Compound masses use separate pieces. Meshes and up to 150 medium-source hulls are generated on demand per library. Each independent object has a culled mesh instance and an individual transform. Existing dense centimeter debris retains its batched path.

## 7 · Materials

[The stone shader](ROCK_MATERIALS.md) uses muted gray, slate, charcoal, brown, blue, green and pale stone. It adds broken quartz and iron marks, fine fractures, sheltered stains, salt, dark wet margins and uneven lichen. Cover below the original surface limits exterior effects and keeps editable weights visible in cuts. Art Style Lab exposes the finish, family, variant, palette, shadow, density, complexity, distance, contact and LOD controls. The display controls are temporary.

## 8 · Distribution

[Placement](BOULDER_DISTRIBUTION.md) uses patch noise, exposure, resistance, surface type, upstream relief, sediment, streams, soil, curvature and candidate land use. Larger neighbors win conflicting claims before support checks. The existing ground layer covers the small end. Ordinary new pieces start at about 42 cm, smaller by water. Exceptional nominal lengths reach 8.4 m. Seed 158 produced an 8.34 m grassy-slope erratic, a mixed-size scree group, a waterline keel and an 8.40 m beach erratic. These were selected from natural placements.

## 9 · Collision

[One streamed static body](ROCK_COLLISION.md) provides reusable convex shapes for pieces at least 68 cm long within 20 m. Changing visual quality leaves this threshold intact. A simulated stale pose 24 cm inside a boulder was moved up 24.5 cm onto its surface. The fixture on 845305 landed on slot (758, −821), held its footing through all three detail settings, evicted the cell and returned. On 158 the moving capsule jumped a 0.726 m rise onto a 3.52 m boulder. The overhang check detected a solid ceiling above the capsule and walked 1.68 m out from beneath it.

## 10 · Editing

The [support checks](ROCK_EDITING.md) test a center and four feet, terrain signs and the buried envelope. Losing support removes the affected object and collider. Undo can restore them. No loose rigid bodies or inventory are involved. Testing uncovered a 4 mm neighbor movement after remeshing and a protrusion through a thin overhang. The stream now refreshes surviving transforms together and checks thickness along two axes. The near-field fixture cut a support, checked disappearance, undid the cut and repeated it.

## 11 · Persistence

A separate writer and reader restored modified terrain and water state through the versioned checkpoint framework for all five generators. The dedicated boulder case retained 13 of 14 nearby objects after excavation. The new process matched all 13 signed IDs, mesh keys and millimeter-rounded positions and found air at the cut. The independent population has no mutable state beyond the support provided by the terrain, so no extra save layer was needed. All fixtures used disposable data directories.

## 12 · Matched geography

The [survey runner](../tests/rock_survey.sh) compared v5 against 504 archived v4 maps. Heights, soil, coastal and water distances, land, wetland, moisture, ridge, valley, district and reachability layers and the chart matched byte for byte. Fourteen derived metrics were compared to [the archived table](character/survey.csv). For 970800–970807 the runner generated both versions and compared height, chart, quads, drainage receiver and route directly. None of the 512 plans reported a drainage gap, uphill link or invalid water result.

| Group | Count | Area range, km² | Mean km² | Minimum main share | Peak range, m | Mean screened harbors | Mean potential farm ha | Missing ascent |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Defaults | 350 | 4.664–5.411 | 5.018 | 97.00% | 78–200 | 12.88 | 129.40 | 1 |
| Held out | 100 | 4.674–5.416 | 5.019 | 97.03% | 78–200 | 12.28 | 126.76 | 1 |
| Control extremes | 54 | 4.571–5.348 | 5.036 | 97.12% | 78–200 | 11.80 | 108.94 | 5 |
| New | 8 | 4.832–5.143 | 4.979 | 97.36% | 78–200 | 13.13 | 127.04 | 0 |

The smallest map margin was 100 m. The bounds remain 4096 × 4096 m horizontally, −96 to 224 m vertically. Strike ranged from −3.136 to 3.137 radians. The survey preserved 60 combined landscape descriptions. Those descriptions include factors beyond geology. Field variation was checked separately in the six native probes and the gallery.

## 13 · Access

The default and held-out ascent searches still failed on 845626 and 723520. Five extreme-control cases also lacked an approach. Separately, the primary harbor tree could not reach the exact summit in 68 of 450 random plans. Agricultural and harbor screens are geographical estimates. The moving controller on 158 reached (−368.01, 166.38, −1374.85) at 117.66 s near the designated summit. This validates one principal ascent. On 845305, the first three harbor starts each found a floor within about 1 m of the requested position. Walking inland for 60 physics ticks covered 3.73, 3.81 and 3.81 m. A full physical search of settlement, farm, valley and coastal routes across all plans remains open.

## 14 · Gallery

See the [visual comparison index](STAGE_04C_VISUAL_COMPARISON.md) for the ground-off controls, simplification and lighting study, two-column comparisons, natural deposits, shelf, library and paired motion. Raw frames stay in the ignored benchmark directory.

## 15 · Rendering performance

At 1600 × 900 the Medium five-view sweep averaged 195.26 FPS uncapped and 59.99 FPS synchronized. Fullscreen Medium at 2880 × 1800 averaged 79.65 FPS uncapped. The matched AC control at 1600 × 900 averaged 190.53 FPS uncapped, giving 102.5% throughput retention. At native resolution the control averaged 83.09 FPS, giving 95.9% retention. The 20,000-object stress fixture reached 125.13 FPS with small batched debris. The [measurement report](STAGE_04C_BENCHMARKS.md) distinguishes these camera loops from streamed traversal. The costliest regression in the native microbenchmarks was generating the new LOD0 signed field, up from 6.06 to 10.62 ms per 35³ probe. The corresponding optimized mesh builds averaged 1.37 and 1.35 ms.

## 16 · Resources

The Medium uncapped sweep used 13.55 MiB more process memory than the matched control, below the 128 MiB objective. The 30-minute visit reached approximately 498 MiB process RSS including the engine, scene and terrain. Growth slowed after the initial visits. Ten-second ground samples averaged 163 draw calls, 316,849 primitives and 23 resident rocks. The maximum sampled number of active owners was 15. The entire visit placed 2,931 objects cumulatively. No objects remained active during high flight. The distance update spent 22.94 ms cumulatively switching collision, excluding solver and eviction work.

## 17 · Endurance

A continuous graphical run on AC and Balanced recorded 107,904 frames over 1,800 s. Average FPS was 59.947. P50, P95 and P99 were 16.665, 17.939 and 18.813 ms. Ground movement covered 8.388 km across a summit ascent, natural overhang, headland jump, cuts, history, reversals and 13 developer site requests before six minutes of flight. Separate walking, sprinting and developer movement averages were 59.95, 59.96 and 59.94 FPS. The worst walk interval reached 48.632 ms during a burst of mesh work. Terrain probes reported zero misses and zero unmeshed samples. The second dig changed the collision ray after 65.745 ms. The engine reported zero extension jobs and zero used voxel blocks after exit. The earlier interrupted launch does not count toward these 30 minutes.

## 18 · Automated verification

| Coverage | Result |
|---|---|
| Cedar Cove and production terrain | Headless and graphical smoke, settings and two-process terrain verification passed. The three Cedar renderer benchmarks completed. |
| Island and character | Island verification, domain controls, earlier map checks, recipe writer and reader and all nine example recipes passed. Modified checkpoint writer and reader passed on v1–v5. |
| 4B.1 | Detail unit checks, stream fixture with excavation and both ground processes passed. The v4 gallery, legacy motion, matched profiles and the extended graphical traversal exercised the existing detail path. |
| Procedural geometry | All 330 mesh arrays were unique and repeatable with valid faces and normals. Two independent graph builds agreed on 176,868 raw channel values. Adjacent X and Z buffers agreed on 399 near-surface samples across the six sites. |
| Adjacent signed cells | Candidate acceptance was identical in reverse order. The six cliff windows retained 135–173 competing claims and 67–76 different geometry keys per window before live support rejection. Negative boundary indexing, separation and the candidate cache bound passed. |
| Support, physics and restoration | Headless and graphical write/read passed. The fixture checked partial burial, five contacts, six terrain levels, 160 active transitions, owner preservation across quality settings, eviction, dig, history, fresh-process restore and cache release. |
| Repeated visits | Twenty graphical visits completed. The last five exit readings averaged 451.63 MiB RSS. The final extension counters were clear. |

The original detail gallery wrapper was interrupted after capture. The archived views and original checkout controls were retained. The later Stage 4C gallery and both paired clips completed. A supplemental tunnel assertion initially sampled some reference values after earlier overlapping brush strokes. The test now records all five original samples before the first dig. The corrected graphical test passed. The tunnel crossed a mesh boundary at (1520, −1648), exposed material 8, introduced no new nearby rock IDs and restored all five point queries on undo.

The [dense High fixture](rocks/verification.jpg) accepted 377 rocks with 298 active collision owners on one body. A 240-frame turn averaged 141.42 FPS. Twelve viewer moves restored the owner count with a 4 KiB RSS change. Integration peaked at 25.05 ms in this synthetic case. Full game preset sweeps averaged 184.61, 172.78 and 155.51 FPS for Low, Medium and High. The separate [timing tables and reproduction commands](STAGE_04C_BENCHMARKS.md) include both material test orders and memory limits.

## 19 · Limits

* Distant stone is carried by the volume. The independent reach is capped at 36 m to stay near real LOD0 supports. The 60–300 m proposals were assessed against cell count and support availability. They were not benchmarked as implemented distant rings. Late arrivals, size fades and discrete geometry changes can be visible.
* The existing planner can still produce a pointed peak. Coarse faces, one prominent low coastal notch and some angular undercut lips remain. The v5 field uses a warped planar grain and a vertical lens, without a general 3D joint network or a global unsupported-fragment pass.
* The projected wash can stretch on certain faces. One pale boulder in the walk shows two conspicuous yellow-green streaks. Surface cover is approximate near shallow openings. Moss, tidal marks and mineral specks are shader treatments.
* Discrete support checks and medium convex shapes approximate the visible forms. Small chips and narrow gaps can disagree with the collider. Hidden inspection geometry still blocks movement. A local support failure removes the object until support returns. Permanent removal and mining are outside this stage.
* Map equality cannot guarantee every physical route, cliff seam or harbor. The measurements cover one laptop, with variable thermal state and finite sampling. Native field cost, first integration overruns and occasional movement stalls remain significant.

## 20 · Recommendations for Stage 4D

Before spending more of the rendering budget, profile the native noise and high-altitude retries, then repeat the movement route with mesh completion times. Test a sparse, long-range representation for a few large erratics only if it can agree with live support and edited terrain. Add a steep-face projection study and more automated physical approaches on the seven difficult seeds. Keep the generator boundary and saved voxel identities intact. No Stage 4D systems were started.
