# Island contributor guide

Stage 1 is a playable coastal benchmark for a cozy San Juan Islands exploration and building game. Preserve warm coastal colors, readable first-person views and the Intel 155U laptop as the performance target. Keep Cedar Cove free of voxels, building and world persistence. Preserve the optional Stage 2A Terrain Lab in `lab/`, its test bounds and benchmarks. Stage 2B lives in production/ and uses the pinned Voxel Tools extension. Keep synthetic validation separate from future Stage 3 geography.

## Future island

* Target an irregular, procedurally generated island with about 5 km² of land excluding surrounding ocean. Allow natural variation of roughly 4.5–5.5 km² across seeds. Use adjustable generation bounds provisionally set to 4,096 × 4,096 m. Keep the test scenes at their current scale.
* Keep 0.5 m voxels for generation, editing and persistent changes. Stream a bounded set of chunks, generate terrain in the background, store modifications sparsely and use distance-based levels of detail (LOD) with lightweight distant meshes. Never increase base voxel size to fit the world.
* Preserve the renderer and performance targets in [README.md](README.md) and the [terrain plan](docs/terrain.md). Keep active memory bounded independently of the area explored.

## Development

* Use Godot 4.8 stable standard Linux x86-64 and typed GDScript. Place Godot at `.tools/godot` or set GODOT to its absolute executable path. Quote paths, especially `cd "/home/cport/Git Games/Island"`.
* Start with `./run.sh`. WASD and mouse move and look, Shift sprints, Space jumps, Escape pauses or resumes, F3 toggles metrics.
* Keep scene flow and settings in game/, temporary mesh generation in coast/, automation in tests/. Use meters, Y up, radians internally and explicit seeds. Do not tie future terrain to the test cove's height function.
* Keep scripts snake_case and tab-indented. Prefer typed parameters, return values and small focused helpers. Keep resource UID sidecars under version control. Exclude engine binaries, generated imports, benchmark logs and local settings.
* For production terrain changes run `./production.sh test` and `./production.sh graphics`. Keep versioned checkpoints separate from the Lab. See [production architecture](docs/PRODUCTION_TERRAIN.md).
* Run `./test.sh` and `./test.sh --graphics` after gameplay changes. Inspect captures under benchmarks/. Use `./benchmark.sh` for rendering changes, one visible window at a time. Record hardware, power profile, renderer, resolution, frame percentiles and limitations. Never use headless timing for GPU claims.
* Preserve user changes. Discuss new runtime dependencies and large architecture changes before adopting them.
