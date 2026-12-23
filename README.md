# Island

A cozy first-person exploration and future building game inspired by Washington's San Juan Islands. **Stage 1** is a playable walk around Cedar Cove plus a repeatable graphics baseline. The fixed cove is disposable test scenery. Stage 2A adds an optional Terrain Lab with editable prototypes. Stage 2B adds a separate streamed terrain test and developer checkpoints. Island geography and building remain future work.

## Planned island

Each seed should produce an irregular island with **about 5 km² of land**, varying naturally from roughly **4.5 to 5.5 km²** excluding surrounding ocean. The provisional 4,096 × 4,096 m generation area includes water and can be adjusted. The extra land gives room for varied geography, secluded bays, larger forests, agricultural regions, multiple potential settlements, longer roads and extensive walking trails.

The [terrain plan](docs/terrain.md) keeps **0.5 m voxels**. Background workers will generate nearby chunks on demand. Distance-based levels of detail and simplified distant meshes will keep long views affordable. Saves will store sparse changes to the seeded terrain. The Intel 155U targets remain 60 FPS at 1600 × 900 Medium, p95 ≤16.67 ms and under 1 GiB of incremental terrain memory.

These are future requirements. Cedar Cove, all three Stage 2A prototypes and their benchmark routes retain their existing sizes. The production test uses synthetic relief across the larger bounds.

## Run on Fedora

In Zed open the Island folder and use its integrated terminal, or use a regular terminal.

```bash
cd "/home/cport/Git Games/Island"
./run.sh
```

The laptop has the verified [Godot 4.8 stable standard Linux x86-64 build](https://godotengine.org/download/archive/4.8-stable/) in the ignored directory `.tools/`. On a fresh checkout, extract that release and set `export GODOT="/absolute/path/to/Godot_v4.8-stable_linux.x86_64"` or place the executable at `.tools/godot`. The launcher also searches PATH for godot4 or godot. Use `./run.sh --editor` to open the project. Cedar Cove requires no add-ons, .NET or build step. Scripts use Bash and standard Linux utilities including timeout.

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
