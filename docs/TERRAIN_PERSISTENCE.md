# Disposable lab saves

For [Stage 2B checkpoints](TERRAIN_SAVE_FORMAT.md), see the separate production notes. Both stages use the same pinned extension.

From a running prototype, press F5 to replace one development snapshot. Press F9 while walking, or choose **Terrain Lab → Load snapshot** after restarting. Switching prototypes or starting a new seed clears unsaved changes. F4 then R opens confirmation to restart the current landscape. Cancel keeps the edits. The saved snapshot remains available. Stage 1 settings and Cedar Cove never enter this file.

* **Within a run**, VoxelStreamMemory backs the native volume. The viewer can move away from changed data and come back. Unedited regions come from the same generator. Smooth generation is uncached by default, so a loaded data block can be a placeholder.
* **Across runs**, user://terrain-lab-1.bin is a Godot binary Variant containing style, integer seed, distance, decoration flag, ordered sphere edits, position, yaw and pitch. Coordinates and brush radii are meters, angles are radians. Each stroke records center, radius, add/remove and material ID. Load builds a fresh volume, moves the viewer to each stroke, waits for editable data, replays the brush and returns to the saved pose. The player waits for ground collision. Collision and meshes are disposable.
* **Limits** include order-dependent replay, native floating-point and mesher changes, linear load time, a single unprotected file and no atomic commit. Use only local test files. A midair pose can settle under gravity. Keep strokes inside terrain bounds. A timed-out replay can be incomplete. Trees remain fixed after digging. This experiment has no migration or corruption recovery guarantees.

## Verification

Run `./test-lab.sh` with the extension installed. It gives each invocation a disposable XDG data home. For each style, the test digs across the x=0 and z=16 m mesh boundaries, adds a mound, hollows out a second cavity below an intact roof, verifies sample occupancy and casts rays through the resulting collision. It then moves the viewer from the meadow to (110, 9, 105), checks the original region loses editability and collision, returns and repeats the assertions. It checks a clean regeneration separately, reloads the disk snapshot after destroying the volume and checks samples, collision and pose again. Position tolerance is 5 cm and angles use approximate equality because the controller decomposes rotations. This verifies selected points. Whole-world byte identity remains untested.

## Later design

For the [planned island](terrain.md#island-generation), record the actual generation bounds, sea level and resolved coastline parameters with the seed. Stream an index of edited regions so loading a save only needs nearby changes. A long walk over untouched ground should add no terrain records. Revisiting an edited bay should restore the same 0.5 m samples and update the distant coastline even after a restart. Keep the Stage 2A snapshot format separate.

Keep [Island's versioned world contract](terrain.md#future-storage-contract). Persist changed finest-level samples keyed by signed XYZ alongside an immutable generator version, material registry, seed and world ID. Evaluate [VoxelStreamSQLite](https://voxel-tools.readthedocs.io/en/latest/api/VoxelStreamSQLite/) as a backend behind Island-owned metadata. Compare it to compressed region records and sparse overrides. Use revision-aware writes, completion checks, bounded dirty queues and an atomic manifest. Rebuild coarse LOD and derived geometry. Load nearby collision before releasing the walker. Test interrupted writes, generator migrations, negative coordinates and boundary edits before adopting any production format.
