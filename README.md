# Island

A cozy first-person exploration and future building game inspired by Washington's San Juan Islands. **Stage 3D** lets you compare, customize and explore independently saved islands. The earlier Cedar Cove walk, editable Terrain Lab and Production Terrain Test remain available as separate benchmarks. Building remains future work.

## Stage 4C.3 · Performance and travel safety

The minimum gaming target is the ASUS Zenbook (155U, Intel MTL, 30 GiB shared, Fedora KDE) at **1600 × 900, Medium, 100%, Compatibility, consistent 60 FPS**. Use the Lenovo 81CT for development and relative measurements only. Higher quality can scale with dedicated graphics hardware.

On a procedural island **Shift + F3** opens a live pedestrian support strip. F3 closes the diagnostics. Settings lets you override Salish material quality and decorative density and range independently of the main preset. Both default to Preset. See the [report](docs/STAGE_04C3_REPORT.md), [reproduction commands](docs/STAGE_04C3_BENCHMARKS.md), [support contract](docs/TRAVEL_SAFETY.md) and [graphics controls](docs/GRAPHICS_SCALABILITY.md).

## Stage 4C.2 · Terrain reliability

Run `./tests/world/contact.sh --headless` for the signed ground and seam fixtures. Run `python3 tests/world/compare.py` for a disposable, sequential 900p comparison with a portable JSON report. The long tests are separate. See the [stage report](docs/STAGE_04C2_REPORT.md), [benchmark commands](docs/STAGE_04C2_BENCHMARKS.md) and [collision findings](docs/COLLISION_RELIABILITY.md).

## Stage 4C.1 · World Benchmark Lab

The [feasibility report](docs/STAGE_04C1_REPORT.md) evaluates populated islands on the current development computer. After installing Godot and the pinned extension, run `python3 tests/world/lab.py test` for headless checks or `python3 tests/world/lab.py D --off` for a disposable village workload. See the [lab guide](docs/WORLD_BENCHMARK_LAB.md), [measurements](docs/STAGE_04C1_BENCHMARKS.md), [architecture](docs/WORLD_ARCHITECTURE.md) and [roadmap](docs/LONG_TERM_ROADMAP.md). The synthetic population is exclusive to the benchmark.

## Stage 4C · Rock formations

**Generate New Island** uses Salish v5. Try seed **845305** and open **F8 → Geology** on the island. Choose a rock family, close the panel to inspect it, browse with **[ ]** and press **R** to walk. The cliff faces and outcrops are editable terrain. Larger loose stones have their own collision. Digging away their support removes them until the ground is restored.

[Field report](docs/STAGE_04C_REPORT.md) · [Before and after](docs/STAGE_04C_VISUAL_COMPARISON.md) · [Formation guide](docs/ROCK_FORMATIONS.md) · [Rock library](docs/BOULDER_GENERATION.md) · [Measurements](docs/STAGE_04C_BENCHMARKS.md)

## Stage 4B.1 · Physical ground details

On a generated island, look down at an upper beach, rocky shoulder or stream margin. **Settings → Ground details** switches physical decoration independently of ground materials. **F8** opens the Art Style Lab. Close the panel and press **G** to compare objects at a fixed pose. The object gallery shows enlarged variations. Use **[ ]** to browse and **R** to walk. Woodland litter remains a lab study.

[Report](docs/STAGE_04B1_REPORT.md) · [Comparison sheets](docs/STAGE_04B1_VISUAL_COMPARISON.md) · [Architecture](docs/GROUND_DECORATION.md) · [Quality](docs/DECORATION_QUALITY.md) · [Benchmarks](docs/STAGE_04B1_BENCHMARKS.md)

## Stage 4B · Procedural ground

Salish now uses detailed ground by default on procedural islands. Enter seed 158 and walk from the landing to the wet sand. Press **F8** and choose **Ground Materials** for six sample sets. Close the panel and use **1–4** for details, **[ ]** for other sets and **R** to walk. With the lab active, **I** identifies nearby terrain and **B** toggles the 4A.1 ground. Settings → Quality controls the production detail level. There is no additional runtime install.

[Report](docs/STAGE_04B_REPORT.md) · [Before and after](docs/STAGE_04B_VISUAL_COMPARISON.md) · [Material guide](docs/GROUND_MATERIALS.md) · [Tuning](docs/MATERIAL_QUALITY.md) · [Offline generation](docs/MATERIAL_GENERATION.md) · [Benchmarks](docs/STAGE_04B_BENCHMARKS.md)

## Stage 4A.1 · Salish

New and saved procedural island visits use **Salish** by default. **Settings → Island style** remembers a different choice, including Original Stage 3D. All four geographic generators retain their original landforms, saves and rules. The new sky adds two faint mainland ridges across the eastern ocean. To hide them, open **F8** in Salish and set **Mainland visibility** to zero.

[Report](docs/STAGE_04A1_REPORT.md) · [Matched views and compass gallery](docs/STAGE_04A1_VISUAL_COMPARISON.md) · [Style](docs/SALISH_VISUAL_STYLE.md) · [Palette](docs/SALISH_PALETTE.md) · [Mainland](docs/DISTANT_MAINLAND.md) · [Measurements](docs/STAGE_04A1_BENCHMARKS.md)

## Art Style Lab

Run `./art.sh` and generate or open an island, or press **F8** on a procedural island in `./run.sh`. Use **Ctrl + 0–5** to compare Original Stage 3D, Natural Pacific Northwest, Cozy Storybook, Detailed Voxel, Painterly Hybrid and Salish. **M** switches lighting comparisons, **H** hides the overlays, **[ ]** select fixed views and **R** returns to walking. **F8** opens the tuning and preset panel. The separate lab launcher remembers its last base style.

See the [lab guide](docs/ART_STYLE_LAB.md), [visual comparisons](docs/VISUAL_COMPARISON.md), [measurements](docs/STAGE_04A_BENCHMARKS.md) and [report](docs/STAGE_04A_REPORT.md).

## Stage 3D · Island character

New islands use the v4 geographical planner with v5 bedrock. Start with a world seed or choose Random island. Open Advanced tendencies to adjust shape, uplands, countryside and water. Check the controls you want to keep and use **Locks → Randomize unlocked**. Compare recent charts, orbit the lightweight 3D relief, or save a recipe before entering. Saved Islands continues to open v1 through v4 with their original generators.

Try 845571 for a large lake, 845530 for sheltered landings or 845310 for dry headlands. See the [report](docs/STAGE_03D_REPORT.md), [controls](docs/GENERATION_CONTROLS.md), [recipe format](docs/GENERATION_RECIPES.md), [50 charts](docs/character/atlas.jpg), [12 rendered islands](docs/character/overviews.jpg), [504-island survey](docs/ISLAND_DIVERSITY_SURVEY.md) and [benchmarks](docs/STAGE_03D_BENCHMARKS.md).

## Stage 3C · Freshwater

Stage 3C introduced Salish v3. Choose **Advanced tendencies → Water** for an independent water seed and six controls. F6 cycles through available geological and water sites. Walk through shallows and use Home to recover. Deep freshwater returns you to shore. V1 and v2 saves retain their original geography.

See the [report](docs/STAGE_03C_REPORT.md), [hydrology guide](docs/HYDROLOGY.md), [map atlas](docs/hydrology/atlas.jpg) and [benchmarks](docs/STAGE_03C_BENCHMARKS.md).

## Stage 3B · Mountains and valleys

Stage 3B introduced Salish v2. Existing Salish v1 checkpoints still use the Stage 3A landscape. Open **Advanced tendencies** for separate coast and geology seeds. Click **New geology** to keep the coast or **New coast** to keep the geological inputs. Choose **10 m contours** for a relief overlay. F6 cycles through sheltered starts, the summit and selected scenic sites.

See the [Stage 3B report](docs/STAGE_03B_REPORT.md), [relief atlas](docs/geology/atlas.jpg), [generation guide](docs/GEOLOGICAL_GENERATION.md) and [benchmarks](docs/STAGE_03B_BENCHMARKS.md).

## Procedural island controls

Install the verified extension with `./install-lab.sh` if needed. Run `./run.sh` and choose **Generate New Island**. Generate by seed or at random, choose a shore marker and press **Start exploration**. F6 travels between shorelines and a high point. F4 opens terrain tools. F5 saves. F9 restores after confirmation. **Saved Islands** loads earlier visits. Save before closing the game.

See [preview and controls](docs/ISLAND_PREVIEW.md), [25 sample islands](docs/islands/atlas.jpg), [generation](docs/ISLAND_GENERATION.md), [verification](docs/ISLAND_VALIDATION.md) and the [Stage 3A report](docs/STAGE_03A_REPORT.md).

## Island targets

Each seed should produce an irregular island with **about 5 km² of land**, varying naturally from roughly **4.5 to 5.5 km²** excluding surrounding ocean. The provisional 4,096 × 4,096 m generation area includes water and can be adjusted. The extra land gives room for varied geography, secluded bays, larger forests, agricultural regions, multiple potential settlements, longer roads and extensive walking trails.

The [terrain plan](docs/terrain.md) keeps **0.5 m voxels**. Background workers will generate nearby chunks on demand. Distance-based levels of detail and simplified distant meshes will keep long views affordable. Saves will store sparse changes to the seeded terrain. The Intel 155U targets remain 60 FPS at 1600 × 900 Medium, p95 ≤16.67 ms and under 1 GiB of incremental terrain memory.

Stage 3A tests these requirements on preliminary geography. Cedar Cove, all three Stage 2A prototypes and their benchmark routes retain their existing sizes. The production test uses synthetic relief across the larger bounds.

## Run on Fedora

In Zed open the Island folder and use its integrated terminal, or use a regular terminal.

```bash
# From the repository root
./run.sh
```

This project uses the verified [Godot 4.8 stable standard Linux x86-64 build](https://godotengine.org/download/archive/4.8-stable/) in the ignored directory `.tools/`. On a fresh checkout, extract that release and set `export GODOT="/absolute/path/to/Godot_v4.8-stable_linux.x86_64"` or place the executable at `.tools/godot`. The launcher also searches PATH for godot4 or godot. Use `./run.sh --editor` to open the project. Cedar Cove requires no add-ons, .NET or build step. Scripts use Bash and standard Linux utilities including timeout.

Choose **Explore**. Move with WASD, look with the mouse, hold Shift to sprint and press Space to jump. Escape releases the pointer and pauses, then resumes. F3 toggles FPS, frame time, draw calls, primitives, engine static memory when available, renderer and scaled 3D resolution. The overlay reports an estimate from the viewport dimensions and scale. Static memory excludes some allocations and is not GPU memory.

Settings are accessible from both menus. Apply or press Escape to save sensitivity, vertical FOV, fullscreen, VSync, quality and render scale to `user://settings.cfg` (usually `~/.local/share/godot/app_userdata/Island/settings.cfg`). Low removes dynamic shadows and flowers, Medium uses 39 m shadows, High adds more grass and extends shadows to 75 m. Start windowed at 1600 × 900 with Medium and VSync. Try 50% scale at 2880 × 1800 fullscreen for a 1440 × 900 3D workload with a full-resolution interface. Walking into deep water returns you to the overlook.

## Stage 2A · Terrain Lab

Run `./install-lab.sh` once on Linux x86-64, then `./run.sh`. The [pinned optional dependency](docs/VOXEL_DEPENDENCIES.md) stays separate from the original executable. To explore the cove as before, choose **Explore**. For the experiment choose **Terrain Lab**, set seed (155 by default), view distance and cedar grove, then choose **Blocky**, **Smooth** or **Hybrid**. Escape → Terrain Lab switches scenes. Starting another run clears unsaved edits.

* F3 adds terrain counters. F6 cycles seven fixed viewpoints. F7 returns to walking. The gallery uses those same positions at seed 155. The beach is ahead of spawn, the mountain is behind and to the right, and the sea cave opens near (32, 6, −36). Jump to climb block steps.
* F4 enables the crosshair. Click left to dig and right to add within 12 m. Scroll for 0.75, 1.5 or 3 m radius. Keys 1–6 select grass, topsoil, subsoil, stone, sand and gravel. Aim away from your feet when adding. R asks before regenerating. F5 and F9 save and restore one [development snapshot](docs/TERRAIN_PERSISTENCE.md).
* Run `./test-lab.sh` or `./test-lab.sh --graphics`. Use `./terrain.sh gallery` for images in `benchmarks/comparison/` and `./terrain.sh throughput 128` for one benchmark per style.

Read the [Stage 2A report](docs/STAGE_02A_REPORT.md), [style and engine comparison](docs/VOXEL_COMPARISON.md) and [measurements](docs/TERRAIN_BENCHMARKS.md). The original comparison remains available alongside Stage 2B.

## Stage 2B · Production Terrain Test

Install the same verified extension with `./install-lab.sh`, run `./run.sh` and choose **Production Terrain Test → Start fresh**. Use F6 to travel, F7 for overhead, Home to recover and F4 to edit. Save with F5 before leaving. F9 or **Restore checkpoint** reloads the selected seed. These are development saves.

See [controls and architecture](docs/PRODUCTION_TERRAIN.md), [completion report](docs/STAGE_02B_REPORT.md) and [benchmarks](docs/STAGE_02B_BENCHMARKS.md). Run `./production.sh test`, `./production.sh graphics` and `./production.sh pacing 256 32 1800` separately. The last command runs a visible 30-minute traversal.

## Check and measure

```bash
./test.sh
./test.sh --graphics
./test.sh --graphics --rendering-method mobile
./benchmark.sh
SIZE=1280x720 ./benchmark.sh gl_compatibility
./run.sh -- --benchmark gl_compatibility
```

The first test runs headlessly. The graphics variant briefly captures the pointer and saves menu, settings, shore and pause PNGs under `benchmarks/`. Both exercise menu transitions, settings, floor contact, walking, sprint, jump, landing, look, F3 and pause. Two additional headless processes test settings across launches in an isolated data directory. Logs and captures are overwritten. Check physical input feel, fullscreen transitions, text at your preferred desktop scale and sustained thermal performance manually.

The benchmark opens visible windows sequentially. Keep them unobstructed. The last command repeats the route with default VSync. The route ignores saved preferences, hides the UI and freezes the walker. The camera follows a 15 s ellipse over the cove with 72° FOV. After 5 s of warm-up it measures one full circuit at Medium, 100% scale. The script checks the selected renderer, active camera, drawn frames and primitive count. It rejects headless and llvmpipe. Average FPS is frame count over elapsed monotonic time. Percentiles are nearest-rank process-loop intervals in milliseconds. These include CPU and presentation waits and are not isolated GPU timings.

## Zenbook results

2026-12-22, Core Ultra 7 155U, 30 GiB shared system RAM, Intel Graphics MTL, Mesa 26.3.2, Fedora 44 KDE Plasma Wayland, Godot 4.8.stable.official.6b1d9928d using X11 via XWayland. Battery discharging, balanced profile, 2880 × 1800 60 Hz panel at 190% desktop scaling. All measured windows reported 1600 × 900. [Recorded output](docs/baseline.md) includes 272,528 primitives at the start of each sample.

| Renderer | VSync | Frames | FPS | Mean ms | p50 | p95 | p99 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Compatibility OpenGL 4.6 | Off | 7500 | 499.94 | 2.00 | 1.99 | 2.37 | 2.92 |
| Mobile Vulkan 1.4 | Off | 1019 | 67.94 | 14.72 | 16.58 | 17.02 | 17.17 |
| Forward+ Vulkan 1.4 | Off | 1147 | 76.47 | 13.08 | 16.40 | 16.99 | 17.17 |
| Compatibility OpenGL 4.6 | On | 900 | 60.00 | 16.67 | 16.69 | 18.30 | 18.69 |

**Compatibility** is the default. It showed the most headroom and averaged 60 FPS with sync. The synced p95 exceeded the 16.67 ms target. The large unsynced gap was also visible in an earlier trial (505, 67 and 86 FPS respectively, rounded). Vulkan intervals clustered near refresh cadence even with VSync disabled. Compositor and driver pacing can affect this comparison. These are engine frames, not distinct images displayed on the 60 Hz panel. Lighting differs across backends, with reduced sunlight energy on OpenGL to compensate for brighter highlights. Short runs on a small static scene cannot predict streamed terrain or sustained performance.

On this desktop the default XWayland path passed graphical smoke tests for all three renderers. Native Wayland Compatibility passed with a smaller logical window (`./test.sh --graphics --display-driver wayland --resolution 840x470`). Native Wayland Mobile at the default window size produced a 3040 × 1710 capture and passed gameplay checks but timed out on exit. Use the default launcher for comparable sizes.

## Project map

* `game/` contains the main scene, menu flow, settings, metrics and CharacterBody3D controller.
* `coast/` contains fixed seeded geometry, simple collision, atmosphere and a water shader. Tree trunks and rocks have approximate collision. Foliage is decorative.
* `tests/` contains the smoke harness, configuration round trip and benchmark route.
* [Contributor conventions](AGENTS.md) cover typed GDScript and validation. [Terrain architecture and future save design](docs/terrain.md) covers island generation, memory estimates and future trials.
