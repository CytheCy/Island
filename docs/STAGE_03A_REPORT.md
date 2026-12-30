# Island · Stage 3A completion report

Stage 3A adds playable, named fictional islands. The generator and editable terrain passed the survey and sustained traversal. The synced P95 goal remains open, and slow retries still push some previews past two seconds. Work stops at preliminary relief.

## Play and restore

Start `./run.sh` with the [verified extension](VOXEL_DEPENDENCIES.md) installed. Choose **Generate New Island**, use Random island or type a signed seed, press Generate and click near a shore marker. Use the wheel to zoom and right drag to pan. Edit the name, choose **Start exploration** and use WASD and mouse. Shift sprints, Space jumps, Escape pauses, F6 travels and Home recovers. See [preview controls](ISLAND_PREVIEW.md).

Use **F4** to edit, Tab to choose a brush and wheel to set radius. **F5** writes a checkpoint. Wait for confirmation before closing. **F9** asks before restoring. Return through the pause menu and choose **Saved Islands** to load a named visit. The [existing publication protocol](TERRAIN_SAVE_FORMAT.md) now records independent island IDs, name, seed, generator, requested and effective settings, measured geography, candidates, chosen landing and pose. Terrain and material changes remain sparse SQLite blocks. Synthetic and Lab saves retain their previous identities. Incompatible island versions are refused.

## Geography and evidence

The [generator](ISLAND_GENERATION.md) places a curved, asymmetric spine of overlapping land masses, oblique limbs and independent recesses. It rescales by dry area before adding [regional and local coast variation](COASTLINE_GENERATION.md), outcrops and provisional shelves. Flood fills distinguish principal land, decorative components and exterior ocean. A second connectivity check erodes the core to catch weak necks. Shelter bearings, depth, clearance, access and slope determine landing candidates. No flattening, roads, docks or settlements were added.

The [100-seed survey](ISLAND_DIVERSITY.md) covered consecutive previously unseen seeds 845301–845400. All passed. Total area ranged from **4.679 to 5.321 km²**, averaging **5.010 km²**. The smallest principal share was 97.086%, the smallest boundary clearance 108 m. Harbor counts ranged from 6 to 22 with a mean of 12.64. These are separated candidate sites, not proven harbors. The closest normalized pair overlapped by 73.9%. The maximum absolute area difference from 2 m resampling was 2,184 m². The 8 m planning grid uses 3.5 MiB plus 0.75 MiB for the RGB chart. Planning and drawing averaged 1.61 s combined with 1.38 s median and 3.36 s P95. Only 71 met the two-second target in this batch. There were 727 retries. See [raw measurements](islands/survey.csv) and [map contracts](GEOGRAPHICAL_MAPS.md).

## Gallery

[25 labeled charts](islands/atlas.jpg) and [six playable islands](islands/landings.jpg) compare plans, beaches, bays and rock faces. All game views come from the native streamed volume. The [full island overview](islands/isle-155-whole.jpg) uses `./islands.sh overview` with a 2048 m request, the viewer at the center, extended ocean and a survey camera at 2,650 m. A first capture using the 6 cm walking near plane showed severe water and shoreline depth interference. A 50 m survey near plane resolved it in that shot. First-person settings are unchanged. Selected full-size captures follow.

| Seed | Views |
|---|---|
| 155 | [Elevated peninsula and islets](islands/isle-155-overview.jpg), [beach](islands/isle-155-shore.jpg) |
| 156 | [Inland high ground](islands/isle-156-inland.jpg) |
| 157 | [Rocky bluff](islands/isle-157-cliff.jpg) |
| 158 | [Sheltered inlet](islands/isle-158-bay.jpg) |
| 159 | [Headland and bay](islands/isle-159-bay.jpg), [coastal viewpoint](islands/isle-159-shore.jpg) |
| 160 | [Offshore land](islands/isle-160-cliff.jpg) |

Run `./islands.sh gallery` for all 30 views and six maps under benchmarks/, then `python3 tests/island_gallery.py` for the second contact sheet.

## Engine, performance and verification

The native graph samples the same floating-point elevation and grade data as the preview. The original 0.5 m SDF, 16³ data, 32³ hybrid Transvoxel meshes, clipboxes, collision gate, walker and edit API stay in use. Six LODs reach a 1024 m request. No dense volume is allocated. Cedar Cove, the optional Lab and the full-size synthetic test remain separate.

The [Intel 155U benchmarks](STAGE_03A_BENCHMARKS.md) used Compatibility at 1600 × 900 Medium, 100% scale. The uninterrupted **30-minute** run used the final generator on AC, balanced, VSync on. It included **8.74 km** in 24 minutes of controller walking and sprinting, then six minutes of elevated streaming. In 108,002 frames it averaged **60.00 FPS**, 16.693 ms median, **18.654 ms P95**, 19.515 ms P99 and 26.359 ms worst. The peak summed job count was 12,766. Peak process memory was 357.0 MiB, around 111.4 MiB incremental. Queue bytes and isolated GPU timing remain unavailable. The unsynced short run suggests a pacing contribution. The P95 miss persists.

The sustained launch took 1.02 s including extra settlement ticks after the preview. A graphical repeat measured a 6.42 ms dig submission, 47.37 ms to changed collision, 122 ms save and 1.55–1.58 s restore. Two separate saves of the same seed preserved their different terrain and materials. Alternating restores checked exact position, yaw and camera rotation before resuming. The thumbnail and preview show original geography.

* [Plan tests](ISLAND_VALIDATION.md) passed reproducibility, independent domain calls, signed coordinates, overlapping sample requests, LOD signs, extreme settings, invalid inputs, schema and the 100-island validation pass.
* Island verification passed headlessly, on XWayland and on native KDE Wayland. Tests covered preview cancellation and history, six real launches in the gallery, safe spawn, brushes, pose restoration, cross-island isolation and scene release. The short route exercised rapid reversals, summit, repeated relocations and 125 active transition masks.
* Cedar Cove smoke, settings and graphics, all three Terrain Lab styles headlessly and graphically, the production two-process headless and graphical tests and all three fixed-cove renderer benchmarks passed. The island-specific alternating-load test used fresh scenes within one process. A larger edited-island crash and restart campaign remains open.

## Visual findings and next decisions

The [far meadow diagonal](islands/isle-155-meadow-legacy.jpg) reproduced at production location 6. Changing the LOD band or vertex transform alone left it visible. Constant unlit color showed no matching open gap. Removing face-normal influence on the same optimized mesh suppressed the line. The revised shader tapers this influence over nearly level ground and the [matched repeat](islands/isle-155-meadow-base.jpg) removed the visible streak. A simplified sliver's shading is a plausible contributor. The exact triangle cause remains unproven.

Coarse samples could color distant meadows with buried soil. Distant cover now uses the grade layer, with existing material weights retained nearby. This approximation can obscure distant paint or excavation colors. Ocean haze extends farther for islands. Angular shorelines, simplified rocky faces, changing narrow silhouettes and distant haze remain visible. No exhaustive guarantee of seam-free rendering or navigation is warranted.

Before Stage 3B, profile candidate rejection and frame presentation, check high-angle shore depth precision and coarse neck survival, stress repeated edits and checkpoint recovery, and budget actual queued memory. Keep versioned geography stable when replacing provisional inland relief. No permanent mountains, drainage, erosion simulation, forests, agriculture, buildings or advanced water systems were started.
