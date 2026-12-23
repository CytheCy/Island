# Island · Stage 2A evaluation

**Status** — Three optional playable terrain studies. No production terrain engine or art style is selected. Cedar Cove remains the default. This stage adds no buildings, inventory, resource loop, island manager or production world generator.

## Explore

From the repository root use `./run.sh`. On another Linux x86-64 checkout first run `./install-lab.sh`. See [versions, license and export verification](VOXEL_DEPENDENCIES.md). **Explore** starts Cedar Cove. **Terrain Lab** opens the study selector, also available from pause. Pick seed 155 and 128 m, leave trees enabled and switch between the three styles. Each launch starts fresh. Save before switching if you want to keep a cut.

1. Walk with WASD, look with the mouse, sprint with Shift and jump with Space. Escape pauses, including access to the same settings. The cove retains its shallow-water recovery. Lab recovery is below −28 m so underground excavation works.
2. Use F6 to cycle identical cameras and F7 to walk again. Let streaming finish between shots. F3 adds style, seed, spacing, configured distance and LOD count, mesh/data block counts, voxel pool usage, tasks and last brush CPU and hit-change latency. Counts measure resident blocks, including blocks outside the camera view. A hit change tracks a fixed ray until it moves over 2 cm or misses. It can be inconclusive. Live worker mesh and collision build times remain unavailable.
3. Toggle F4, point at nearby ground, click left to remove or right to add. Wheel selects a 0.75, 1.5 or 3 m radius. Use 1 grass, 2 topsoil, 3 subsoil, 4 stone, 5 sand or 6 gravel. The ray reaches 12 m. Additions near the player are rejected. Try a cut across x=0, z=16 just behind spawn. R asks before regeneration.
4. F5 replaces one temporary snapshot. F9 rebuilds the volume and replays it. See [persistence and verification](TERRAIN_PERSISTENCE.md).
5. Inspect the [labeled gallery](terrain-gallery.jpg) and [visual and architecture comparison](VOXEL_COMPARISON.md). Full-resolution captures are in `benchmarks/comparison/`. Regenerate with `./terrain.sh gallery`.

## Implementation

The lab dynamically loads Zylann's optional v1.7x GDExtension classes through an isolated script on standard Godot 4.8 stable. The original launcher, renderer, VSync preference and settings file are retained. A native graph produces volumetric samples from the shared seed. Blocky uses a culled model library. Smooth and hybrid use editable Transvoxel SDFs with packed material weights, transition geometry and a common shader. Hybrid applies native mesh simplification and mixes face and interpolated normals. All use the same lighting, water, cove tree geometry, camera and controller. The terrain-only switch omits the tree batch and its collisions.

The 0.5 m grid maps 16³ native data blocks to 8 m spans and 32³ mesh blocks to 16 m spans at full resolution. The lab uses native workers (seven reported here), a streaming viewer, full-resolution collision for SDF and viewer-wide collision for blocks. The default block test bounds are 256 × 96 × 256 m, enlarged horizontally for 256 m tests. Smooth bounds extend farther for coarse LOD. The three default SDF levels sample at 0.5, 1 and 2 m. The 256, 512 and 1024 m requests add one level each. Requested distance is a budget. Chunk alignment, minimum LOD extents and terrain boundaries influence what actually loads.

## Correctness and failure investigation

| Check | Observed outcome |
|---|---|
| Original suite | `./test.sh` and `./test.sh --graphics` passed. A clean copy without the extension also passed headless smoke and settings. Inspected menu, settings, shore and pause images. |
| Cove baseline | `./benchmark.sh gl_compatibility` passed on XWayland, 1600 × 900, sync off. 529.14 FPS, P50/P95/P99 1.88/2.19/2.93 ms, 272,528 starting primitives. The [original record](baseline.md) is preserved. |
| Lab | `./test-lab.sh`, `./test-lab.sh --graphics` (XWayland 1600 × 900) and `./test-lab.sh --graphics --display-driver wayland --resolution 840x470` (native 1596 × 893) passed and exited. Tested Compatibility on both backends. |
| Generator | Repeated seed and changed seed samples, negative transforms, tunnel air/roof, buried solid and block sizes passed. A 16³ channel probe at voxel heights −48 and 96 reported uniform compression for both type and SDF before explicit recompression. |
| Edits | All styles changed occupancy and collision across boundaries. At the dig and mound probes blocky returned 5.5 and 10 m. Both SDF styles returned 5.25 and 9.75 m. Buried cavity and roof samples held. Disabled and paused clicks, actual crosshair removal, view switching, confirmation and reset passed. |
| Storage | Original data and collision left the viewer's area on teleport. Returning recovered edits. A fresh volume regenerated clean terrain. Separate disk replay recovered the cuts, addition and pose. |
| Cleanup | Repeated switches to Cedar Cove released old terrain nodes. The suite saw zero queued general tasks and zero voxel pool bytes in use after cleanup. Workers remain available in the shared pool while Godot runs. No orphan or RID leak report in final graphical game exits. |

The first import of an unregistered extension aborted on shutdown. Pre-registration passed clean installation and Linux release export. The block sphere initially wrote a material on removal. Explicit air writes fixed it. Replaying a brush as soon as a data block became writable could leave stale collision. Replay now waits for native jobs to settle before each operation and after the last.

The legacy SDF octree sometimes returned editable samples but missing ground collision after a jump of about 144 m, even after its queue drained. That is a correctness failure despite good frame times. The lab now uses clipboxes for both SDF styles. The release stress run (`tests/export_lab.sh --stress`) passed five successive away/return cycles per style at 64 m, plus disk restore. These tests wait for streaming between jumps. They do not prove safety under continual teleportation. No change to the library itself was made.

## Performance and memory

On the Intel 155U laptop, Fedora 44 KDE, Mesa MTL, balanced profile on battery, the 128 m Compatibility throughput route ran one 30 s circuit after a 10 s warm-up. These are 1600 × 900 Medium results at 100% scale with VSync off. The smooth paths use clipboxes. See [full timing, memory, editing and thermal tables](TERRAIN_BENCHMARKS.md) for method and limitations.

| Style | FPS | Median ms | P95 ms | P99 ms | Mean draws | Mean primitives |
|---|---:|---:|---:|---:|---:|---:|
| Blocky | 223.44 | 4.28 | 5.36 | 13.61 | 268 | 745,430 |
| Smooth | 510.80 | 1.93 | 2.40 | 3.34 | 78 | 336,153 |
| Hybrid | 627.29 | 1.57 | 1.95 | 2.60 | 79 | 196,198 |

| Style | Peak process MiB | Estimated increase MiB | Spawn collision ms | First observed empty queue ms |
|---|---:|---:|---:|---:|
| Blocky | 763 | 530 | 519 | 1,693 |
| Smooth | 328 | 94 | 684 | 685 |
| Hybrid | 305 | 72 | 629 | 629 |

All three averaged 60 FPS in separate five-minute VSync runs. P95 was 18.34–18.69 ms, above target. No frame sampled there exceeded 26 ms. Those SDF runs used the earlier octree. The shorter runs above represent current clipbox behavior. There was no long-duration repeat after changing streamers. CPU package temperatures reached 62 °C in the sustained tests. Some headless development and export checks were running concurrently. The cove and terrain routes have different workloads.

At 256 m blocky reached 2,086 MiB process high water and an estimated 1,852 MiB increase. It averaged 77.36 FPS but missed the P95 target even without VSync. The first empty queue took 10.1 s. Smooth and hybrid stayed below 100 MiB estimated increase on the same half circuit. The clipbox 64 and 128 m requests had the same 6,444 data blocks at the reference point. Minimum LOD bands and block alignment make a smaller request an unreliable way to halve cost.

Removal and addition changed the XWayland test rays in 31–63 ms. The native Wayland block removal took 696 ms, a responsiveness failure requiring replication. A single test per operation cannot establish typical behavior. No consistent collision guarantee follows from frame pacing alone.

## Recommendation for review

* **Technology.** Keep the pinned Voxel Tools extension as the leading candidate for another experiment. Prefer VoxelLodTerrain, clipbox streaming and Transvoxel. The standard editor and Linux export both work. The octree collision failure and first-import crash make regression tests important. The comparison document explains where a custom C++ GDExtension could add value. There is no measured justification for owning a new engine today.
* **Visuals.** Explore hybrid first and compare it directly with smooth at the cliff, peak and cave. Hybrid reduced the typical triangle workload substantially. Smooth avoids some of the hybrid's jagged simplification marks. Blocky has an immediately legible silhouette and mineral layers at the expense of traversal steps and expensive long views. The final art choice stays open.
* **Scale.** Keep the [future 5 km² land target](terrain.md#island-generation) separate from the size of these tests. Start future trials at 0.5 m, 16³ native data blocks, 32³ mesh blocks, 128 m requested view, three levels and nearest-level SDF collision. Other configurations may perform better. Evaluate coarser distance bands against shoreline continuity. Keep small decorations independent of the grid.
* **Display.** Retain Compatibility with VSync. The 2880 × 1800 fullscreen test at 50% render scale reported 1440 × 900 for 3D. It achieved roughly 60 FPS with P95 between 17.06 and 17.23 ms, still over budget.
* **Possible Stage 2B, after a decision.** Start with the chosen look and a bounded multi-cell streaming trial. Repeat the five-minute route on clipboxes, stress rapid reversals while editing, instrument revision-to-collision latency and compare 16 versus 32 mesh blocks. Check grazing seams, thin roofs, undercut stability and regeneration of edited vegetation patches. Prototype versioned sparse sample storage only after the representation is chosen. Defer buildings.

## Remaining limitations

The field is a test slice. The distant backdrop can end abruptly. Fixed vegetation does not move with excavations. The hybrid cliff shows repeated triangular marks, and sparse viewpoints cannot rule out intermittent LOD seams. There is no automatic step-up, undo, fluid simulation, collision-safe recovery from every possible edit or protection against a damaged development save. The integration suite samples selected points. Worker tasks and pool counters cannot prove absence of every native leak. The export exercise was headless. Unattended route results should be repeated under controlled AC and battery conditions before making hardware guarantees.

The distant hybrid probes at 512 and 1,024 m used five and six LODs and peaked at 303 and 306 MiB of process memory. They support further reduced-detail tests. Fog, a finite ocean and sparse content prevent a claim of usable kilometer-scale visual fidelity. Forward+ ran successfully but showed lower throughput than Compatibility, including two results clustered around 60 FPS despite disabled sync. See the [complete run matrix](TERRAIN_BENCHMARKS.md#short-runs-on-the-interactive-streaming-configuration).
