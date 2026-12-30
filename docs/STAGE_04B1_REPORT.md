# Island • Stage 4B.1 field report

**Procedural islands now stream non-colliding physical ground objects.** Try seed 158. Press F8, close the panel and press G to compare at the same pose. The [shore finds](details/coast.jpg), [variation studies](STAGE_04B1_VISUAL_COMPARISON.md) and [benchmark tables](STAGE_04B1_BENCHMARKS.md) show the visual change and cost. Stage 4C has not started.

## 1. Machine and dependencies

The available checkout still ran on a Zenbook with the reference Intel Core Ultra 7 155U. No separate new host was accessible. Fedora 45 KDE Plasma Wayland, Linux x86-64, 12 cores with 14 logical CPUs, 30 GiB shared RAM and about 24 GiB available at inspection. Integrated Intel Graphics MTL with Mesa 26.3.2 reported accelerated OpenGL 4.6 and Intel Vulkan 1.4. The display was 2880 × 1800 at 60 Hz and 190% scale. Compatibility remains the default. The display checks covered XWayland and native Wayland. A driver capability report alone does not qualify another renderer.

The ignored .tools/godot executable reported 4.8.stable.official.6b1d9928d. The archive matched the [pinned SHA-256](VOXEL_DEPENDENCIES.md). Both installed x86-64 editor and release libraries matched their archived bytes. The extension was registered. The four existing wash, marks, shingle and duff resources loaded with their expected dimensions. No reinstall or runtime dependency was necessary. Bash, Git, standard Linux tools, Python 3 with Pillow and NumPy, FFmpeg, glxinfo and vulkaninfo were available. The generated UID sidecars accompany the new scripts and shader.

## 2. Portability and authorization

The working tree was clean on arrival. The project already resolved the launch directory relative to each shell script. The two machine-specific directory examples in the contributor guide and README were replaced. AGENTS.md now authorizes foreground and fullscreen work, automation, sustained benchmarks, profiling and capture. The isolated fixture launchers continue to create disposable data directories. Linux process memory and sysfs power readings are test instrumentation. None is required by the game.

## 3. Baseline

Before adding objects, headless gameplay, settings and production write/read passed. The graphical 4B ground fixture restored at zero mean channel difference. The pre-change 1600 × 900 Medium Compatibility sweep averaged 232.70 FPS uncapped and 59.99 synchronized. The host changed power source between test series. Sections 13–15 use the appropriate within-session control.

## 4–6. Object library

The [architecture guide](GROUND_DECORATION.md) maps the modules. Each visit owns a streamer, a support sampler and a shared MultiMesh pool. Each of 19 families has three seeded shapes per complexity setting. The pool generates up to 57 variants at any one quality. The three levels together cover 171 possible forms.

The [library](PROCEDURAL_OBJECT_LIBRARY.md) covers rounded pebbles, flat beach stones, angular stone, layered fractures, embedded rock, gravel, clumps of soil, shell chips, complete and worn shells, sea glass, driftwood, broken twigs, bark, leaves, evergreen needles, pinecones, moss and organic debris. A complete shell can be a clam, mussel or spiral. Forms combine irregular rings, offset crowns, ribbed sectors, tapered sweeps, folded blades and staggered scales. Catalog lengths are in centimeters. Dimensions, orientation, pigment, exposure and burial vary per instance. The earlier material masks still supply fine grains.

## 7–10. Placement and changes

[Multiscale fields](GROUND_DISTRIBUTION.md) group candidates within regional and local patches. Coastline height, shelter, exposure, slope and live material bias broken tidelines and gravel. Submerged choices stop beyond 6.5 cm and exclude litter. Freshwater follows the live suppression-aware query. Hardness, grade, elevation and curvature favor fractured pieces at rock contacts. Turf remains sparse. The inspection bench demonstrates woodland litter without assigning an island forest.

[Support](DECORATION_EDITING.md) uses downward LOD0 rays, normal alignment and cached generated and live voxel buffers. Pieces over 13.5 cm require additional contact checks. The original column guards against putting new natural litter on deep excavated floors. Every brush or history change immediately drops overlapping records and defers local repopulation until meshing quiets. Checkpoints store no decoration data.

The signed-grid unit fixture checked 1,362 candidate slots across four adjacent cells. It compared identical runs and distinct family seeds. A six-meter beach sample reproduced 263 records after quality changes and eviction from both sides. A dig reduced it to 229. Undo restored the original sample and redo reproduced the excavation. Separate paint, gravel and creek edits also passed. After the existing cross-block mound, smooth, level, paint and excavation sequence, 42 records near the negative boundary matched in fresh processes by ID, variant, millimeter-rounded position and color. This held headlessly and on both graphical display backends.

## 11–12. Bounds and presets

[Eight-meter cells](DECORATION_STREAMING.md) follow the existing viewer. Two outstanding worker tasks at most prepare candidates. A soft 1.15 ms integration slice checks at most 56 candidates. Each accepted record occupies one dense batch slot. Distances contract opaque geometry individually. No new movement body, terrain viewer, voxel channel, material ID, recipe field or save revision is involved. The 0.5 m terrain and existing approximate five-square-kilometer generation target remain intact.

[Quality](DECORATION_QUALITY.md) selects density factors 0.29, 0.67 and 1.0, distance limits 8, 16 and 24 m and nominal ceilings 2,500, 5,000 and 10,000. Per-cell quotas further constrain the actual maximum. High enables selected shadow casters. Medium leaves casting off. Longer distances are outside the current tested design because the collision footprint and value of centimeter silhouettes diminish there.

## 13–15. Costs and endurance

In the matched battery-powered five-site comparison at 1600 × 900, the off pass gave 207.09 FPS and Medium gave 187.02 FPS, **90.3% retention**. Medium averaged 59.94 FPS synchronized. At 2880 × 1800 fullscreen, Medium and High averaged 88.05 and 82.69 FPS uncapped. These are engine rates. A separate dense shore run reached 10,332 active objects. A controlled bench with 20,000 centers inside the frustum reached 125.41 FPS with four draws and 1,120,258 reported primitives. The Medium shore RSS difference was 1.76 MiB. The stress pass difference was 19.7 MiB. Both include allocator and engine effects.

On AC, one continuous 1,800-second graphical run measured 107,940 frames at 59.97 FPS, P50 16.660 ms, P95 17.982 ms and P99 18.843 ms. The worst walk interval was 40.488 ms. The P95 target remains open. Travel totaled 8.44 km with the summit, 13 site visits, 15 reversals, a dig, undo, redo and six minutes at altitude. No missing-support or unmeshed-ground event was recorded. Process RSS rose 29.7 MiB over the timed interval. The [full measurements](STAGE_04B1_BENCHMARKS.md) distinguish movement, relocation, edit timing, instance estimates, geometry and memory.

## 16. Regression checks

All final runs below passed. Save tests used disposable fixture directories. No personal world was used.

| Area | Verification |
|---|---|
| Ground details | Headless, XWayland at 1600 × 900 and native Wayland at 1596 × 893. Both graphical restores measured zero mean absolute channel difference on the sampled frames. |
| Geometry and distribution | All 171 meshes had finite, nondegenerate triangles and unit normals. The arrays are unindexed. The fixture checked signed addressing, slot uniqueness, stable IDs, family seeds, shell removal, nested quality samples, water depth, slope, burial and excavation rejection. |
| Streaming and cleanup | Five disable and enable cycles, inspection and return, bidirectional eviction, local edits, bounded work, a released MultiMesh weak reference and drained voxel tasks. Twenty additional graphical visits covered seeds 155–174. |
| Gameplay and terrain | Smoke and settings round-trip, Terrain Lab and production terrain write and restore passed headlessly and graphically. The independent Cedar Cove benchmark completed. |
| Geography and saves | Plan, geology, hydrology, character, recipe and example checks passed. Island verification passed headlessly and graphically. Restart wrote and read all four generation versions. All four access corridors reached 25 of 25 approach samples. |
| Existing art | Preset and visual contract checks passed headlessly and on both display backends. Legacy art restored versions 1–4. Both graphical backends passed the earlier 4B material fixture. |

Two timing issues in the test harness surfaced during development. The new snapshot check now waits until the stream has scheduled its initial cells and drained its queue. A temporary retry in the shared test helper could read a freed terrain after returning home. I removed the retry and repeated island verification in both modes. The corrected local evidence is in benchmarks/details/recheck.log, verify-fixed.log and verify-graphics.log. The original art benchmark keeps decoration off unless the new traversal is requested. A short graphical rerun confirmed that the new route still enables Medium.

## 17–18. Inspection and reproduction

The [visual gallery](STAGE_04B1_VISUAL_COMPARISON.md) links 14 large sheets and both matched walking clips. The local source frames and higher bitrate copies are in benchmarks/details/. Open Settings for the independent physical detail switch. On a procedural visit, F8 opens Ground Details in the scrolling list. Choose a family or a material group, close F8, use brackets to browse, G to compare, R to walk and F3 for counters. B still compares the underlying ground shaders. The lab density, family controls, range, geometry, shadows, seed offset and grid are temporary.

Run the following separately from the repository root. Set SIZE for a different native panel. The profile and traversal require a real display.

```bash
./tests/details.sh test --headless
./tests/details.sh test
TAG=-wayland ./tests/details.sh test --display-driver wayland --resolution 840x470
./tests/details.sh profile
./tests/details.sh traversal
./tests/details.sh gallery
./tests/details.sh motion
```

## 19. Limitations

The short detail radius, first-use construction and partial population during fast moves can be visible. A few repeated shapes are easiest to identify in dense gravel. Thin pieces can intersect slopes and selected shadows cost additional draws. Tiny debris and the painted material can compete for contrast. The original-surface test is a local approximation. Edited or extreme ledges may reject placements. Persistent object overrides, interactive collision, canopy assignment and dynamic water are outside this stage. No second host, other GPU vendor, packaged export or exhaustive seed survey was tested.

## 20. Next investigation

For Stage 4C, first reproduce recurring ledges and triangular formations with objects toggled off. Compare original SDF columns, simplified LOD0 contacts and distant transition meshes at the archived cliff and summit poses. Separate generation changes from meshing artifacts before deciding whether geography needs a new version. Retain legacy saves, the current physical resolution and the same reference route. No geological changes were made here.
