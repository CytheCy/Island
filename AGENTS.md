# Island contributor guide

Stage 1 is a playable coastal benchmark for a cozy San Juan Islands exploration and building game. Preserve warm coastal colors, readable first-person views and the Intel 155U laptop as the performance target. Keep Cedar Cove free of voxels, building and world persistence. Preserve the optional Stage 2A Terrain Lab in `lab/`, its test bounds and benchmarks. Stage 2B lives in production/ and uses the pinned Voxel Tools extension. Keep synthetic validation separate from future Stage 3 geography.

## Permanent performance priorities

The minimum intended gaming computer is the ASUS Zenbook with Core Ultra 7 155U, integrated Intel MTL graphics and about 30 GiB shared RAM on Fedora KDE. Target consistent 60 FPS at 1600 × 900, Medium, 100% scale, Compatibility. The Lenovo 81CT (i5-8250U, UHD 620, 7.5 GiB, Fedora KDE) is for development, debugging and local relative comparisons only. Continue feature work there even below target. Never cap world complexity or game memory to fit it or add a separate Performance preset.

Keep Low, Medium and High functional. Leave room above Medium for richer forests, longer presentation distances, detail, lighting and water on dedicated GPUs. Add Ultra only with measurable features. Keep manual settings, geography, collision, persistent identities and simulation independent. Never silently lower quality.

Run the [4C.3 matrix](docs/STAGE_04C3_BENCHMARKS.md) for changes to coverage, rendering or resource lifetime. Keep the biased viewer in the disposable lab. Preserve the edit gate through every LOD, the single native viewer, independent comparisons of misses and sweeps, and the exact saved pose.

## Future island

* Target an irregular, procedurally generated island with about 5 km² of land excluding surrounding ocean. Allow natural variation of roughly 4.5–5.5 km² across seeds. Use adjustable generation bounds provisionally set to 4,096 × 4,096 m. Keep the test scenes at their current scale.
* Keep 0.5 m voxels for generation, editing and persistent changes. Stream a bounded set of chunks, generate terrain in the background, store modifications sparsely and use distance-based levels of detail (LOD) with lightweight distant meshes. Never increase base voxel size to fit the world.
* Preserve the renderer and performance targets in [README.md](README.md) and the [terrain plan](docs/terrain.md). Keep active memory bounded independently of the area explored.

## Development

* Use Godot 4.8 stable standard Linux x86-64 and typed GDScript. Place Godot at `.tools/godot` or set GODOT to its absolute executable path. Locate the checkout on the current machine and quote paths containing spaces.
* Start with `./run.sh`. WASD and mouse move and look, Shift sprints, Space jumps, Escape pauses or resumes, F3 toggles metrics.
* Keep scene flow and settings in game/, temporary mesh generation in coast/, automation in tests/. Use meters, Y up, radians internally and explicit seeds. Do not tie future terrain to the test cove's height function.
* Keep scripts snake_case and tab-indented. Prefer typed parameters, return values and small focused helpers. Keep resource UID sidecars under version control. Exclude engine binaries, generated imports, benchmark logs and local settings.
* For production terrain changes run `./production.sh test` and `./production.sh graphics`. Keep versioned checkpoints separate from the Lab. See [production architecture](docs/PRODUCTION_TERRAIN.md).
* Run `./test.sh` and `./test.sh --graphics` after gameplay changes. Inspect captures under benchmarks/. Use `./benchmark.sh` for rendering changes, one visible window at a time. Record hardware, power profile, renderer, resolution, frame percentiles and limitations. Never use headless timing for GPU claims.
* Preserve user changes. Discuss new runtime dependencies and large architecture changes before adopting them.

## Dedicated development computer

Foreground, fullscreen and windowed testing, automated play and graphical integration, long benchmarks, screenshot and video capture, renderer comparisons, profiling, shader compilation and stress tests are authorized. Use available CPU, GPU and memory as needed. Desktop multitasking imposes no workload restriction. Keep graphical benchmarks sequential for comparable results and use headless execution for suitable correctness checks. Preserve ordinary manual play, portability, Compatibility and the Intel 155U reference target. Identify the actual host, display, driver and power conditions on each machine. Compare software using matched local baselines.

## Physical ground details

Keep [ground objects](docs/GROUND_DECORATION.md) separate from physical material IDs, the saved plan and terrain collision. Use `./tests/details.sh test` for the isolated write/read fixture. Run `./tests/details.sh profile`, `gallery`, `motion` and `traversal` sequentially for rendering changes. The last runs for 30 minutes. Set SIZE for a different native resolution. Keep raw captures and logs in benchmarks/ and selected comparison sheets in docs/details/.

## Populated world feasibility

Keep [World Benchmark Lab](docs/WORLD_BENCHMARK_LAB.md) experiments in tests/world/ behind the disposable launcher. Use `python3 tests/world/lab.py test`, then run graphical cases sequentially. Keep machine logs and captures under benchmarks/world/. Do not use real saves or infer production capacity from proxies. Preserve native viewer ownership, versioned generators, physical collision independent of visuals and persistent IDs independent of scene nodes. See [architecture](docs/WORLD_ARCHITECTURE.md) and [evidence](docs/STAGE_04C1_BENCHMARKS.md). The proposed budgets and future stages are planning guidance.

## Stage 4C.2 verification

Run `./tests/world/contact.sh --headless` and `python3 tests/world/compare.py` after streaming changes. Check raw center misses separately from exact retries and shape casts. Compare raw field bytes before accepting generator changes. See [commands and run lengths](docs/STAGE_04C2_BENCHMARKS.md). Keep the survey camera and resource telemetry in the disposable lab. Preserve the movement, relocation and save barriers.
