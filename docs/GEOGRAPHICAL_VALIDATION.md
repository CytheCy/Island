# Stage 3D validation

## Hard checks

* Reject unsupported versions, wrong counts, invalid seeds, nonnumeric or nonfinite settings and fractions outside 0–1 other than the −1 Auto sentinel. Verify the chosen configuration again through the versioned catalog and checkpoint metadata. A recipe also checks its selected site and the regenerated chart digest.
* Keep the [original acceptance rules](ISLAND_VALIDATION.md). The seed is fixed for up to 64 indexed proposals. Reject clipped or oversized scratch maps, use the 8 m sign mask for 4.5–5.5 million m² of land, enforce a 96 m ocean margin, at most 12 components, 97% principal land, and 99.5% connectivity of the main core beyond 12 m. Keep open ocean connected. Require sheltered landings. The v4 finalizer rejects nonfinite heights and heights reaching either vertical bound as well as plans without a screened landing.
* The world stays at 4,096 m square, −96 to +224 m vertically, sea level zero. The worker stores bounded planning arrays, sparse water data and a chart. The playable native graph uses a 2 m surface image, 0.5 m finest SDF samples, Transvoxel and six clipbox levels at the normal 1,024 m request. There is no dense full-resolution volume.
* Both D8 traversals must process every land cell in topological order. The [survey harness](../tests/hydro_survey.gd) checks receivers, increasing contributing area, watershed identity, terminal conservation, retained levels, valid wet endpoints and tributary joins. It probes wet centerlines at quarter intervals between inland samples for dry gaps and rises over 25 mm.
* Actual entry remains conditional on local mesh readiness, a collision ray, slope and capsule clearance. Unsafe requests may move to a different supported site. A planning pass cannot certify a particular live spawn after editing.

The retry index, accepted spine, center, scale and relaxed first seven inputs are recorded in plan.info. Relaxation eases elongation, coastal noise, bays, peninsulas and islets toward 0.28 from proposal index 5 to 24. Resolved settings in plan.settings remain the replay inputs. Failure reports the seed's problem instead of substituting another island.

## Soft screens

Real islands can have very little dry farmland, unusual relief, no qualifying village, no lake or a difficult summit. Coast length, morphology, labels, route access, saturation and placement areas guide review. None of those soft scores requires an island reroll. See [survey](ISLAND_DIVERSITY_SURVEY.md) and [placement](PLACEMENT_SUITABILITY.md).

## Reproduction

Run from the project root using the existing Godot and extension. Python, Pillow, NumPy, SciPy and DejaVu Sans are for offline analysis. Survey binaries require about 3.6 GB before galleries and logs. The shell launchers isolate playable saves. Run graphics commands sequentially.

```bash
./run.sh --headless --import
./run.sh --headless -s tests/island_plans.gd
./run.sh --headless -s tests/geology.gd
./run.sh --headless -s tests/hydrology.gd
./tests/character.sh
./tests/character_survey.sh
./tests/character_survey.sh held
python3 tests/character_gallery.py
./tests/character_survey.sh timing
python3 tests/character_gallery.py landings
./islands.sh restart
./islands.sh verify --headless
./islands.sh verify --display-driver wayland --resolution 840x470
./islands.sh verify
./islands.sh banks
./islands.sh travel
./islands.sh character-travel
./islands.sh water-hike --headless --fixed-fps 60
./islands.sh ascent --headless --fixed-fps 60
./islands.sh corridors --headless --fixed-fps 60
./islands.sh repeat --headless
./islands.sh inspect
python3 tests/character_gallery.py gallery
```

Check script errors and completion markers. The fixed-step routes test the capsule. Only visible, real-time runs are used for presentation timing. Unit tests also compare land masks, independent geography changes, archive expansion, interrupted generation, invalid values, route data and fresh-process recipe playback. A successful run is evidence for those probes and cases only.

To repeat just the twelve wide shots after a camera change, run `./islands.sh overviews --disable-vsync` followed by `python3 tests/character_gallery.py gallery`. To inspect a missed landing, use `ISLAND_CORRIDOR_SEED=158 ./islands.sh corridors --headless --fixed-fps 60`. The route harness logs spawn fallback before attempting the next waypoint.

## Compatibility references

The legacy map test pins SHA-256 digests from the December 23 survey artifacts for 845301. V1 compares the raw height field. V2 compares heights, grade, soil, coast distance, components, mountain, valley and ridge. V3 compares heights, soil, coast and both freshwater distances, components, wetland and moisture. Payloads are in the original survey writer order on the pinned Linux build. These reference digests keep the test usable without the large binary files.

The restart harness creates four local checkpoints using the version-specific writers and opens them in a second process. It compares exact metadata and verifies edits, pose and water masks. The desktop verification also exercises three unique identifiers sharing one v4 coast. Legacy data checks and fresh SQLite round trips cover different failure modes. No archived personal databases are needed or opened.
