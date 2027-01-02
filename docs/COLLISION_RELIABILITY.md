# Collision reliability · Stage 4C.2

Run `./tests/world/contact.sh --headless` and then `./tests/world/contact.sh --disable-vsync --resolution 1600x900`. The script requires a disposable home, uses production bodies, and exits on a two-sided walk, gap, restore or controlled sweep failure. See [the fixture](../tests/world/contact.gd). The synthetic flat island and Salish 158 occupy separate visits. No support proxy is installed.

## What missed

The [old G run](STAGE_04C1_BENCHMARKS.md) counted 1,237 misses. Its camera follows a polyline on an 8 m grid. Many intervals have **exactly** constant X or Z. A point query intersects triangles, whereas `is_area_meshed` reports local coverage. They can disagree on a resident, continuous surface. The old log does not contain all 1,237 positions, so an individual retrospective classification is impossible.

On the Zenbook, the fresh 90 s G control had 5,392 probes. All 88 misses lay on grid lines, 54 on 16 m lines and 34 on other 8 m lines. The uncapped 80 km/h control had 69 misses in 3,726 probes, split 40 and 29. Every missed center had a capsule sweep hit. Neither control had an unmeshed center. The lab still counts raw misses, offsets, casts and exact retries independently.

The stationary test sampled X from 1312 through 1344 exclusive in 1/128 m increments along Z 408 and 416. Both headless and graphical tests found 114 misses in 8,192 casts. The first twenty points missed on all 600 repeats over 30 physics frames with zero jobs outstanding. At X 1323.0234375, Z 408, two triangles of the **same** collision body cover the exact projected point on their shared edge from X 1323 to 1323.5. Both sides hit within 0.25 mm at Y about 6.052. Changing only the vertical extent changed the result. No replacement, movement, active LOD transition, or unfinished job is needed to reproduce this case. The evidence implicates numerical inclusion at a triangle edge. It does not identify the internal floating-point instruction. Z 408 is inside a 16 m mesh block.

## Correction and limits

[Landing](../production/terrain.gd) tries the original vertical ray first. On a miss it tries shorter segments from the same origin on the same column, restoring the original parameters. No cast extends beyond the original interval. All 114 missed centers in the controlled scan were recovered, with zero missing player-sized sweeps. The normal, clearance, freshwater, meshing, rock readiness and saved pose checks remain. Offset hits are never substituted. A shorter segment may still fail on an exact edge. A cast across a cliff lip, a tunnel roof, or the far side of an opening cannot authorize travel. There is no universal snapping rule.

On the synthetic field the actual controller walked and sprinted diagonally in both directions with no floor loss. All 2,564 signed flat probes and downward capsule sweeps hit. Digging at (−8, 12.2, −8) removed local support even though the bank still supported the wheel. Filling restored a higher collider. Two successive save and reload cycles checked it. Graphical collision changes were visible after 23 and 28 ms on that run. These are end-to-end publication observations, including physics scheduling. See also the production gallery, [overhang and jump route](../tests/rock_route.gd) and [rock excavation and tunnel test](../tests/rock_test.gd).

## Forward coverage

Four 16 cm sphere casts at ±1.3 m fore/aft and ±0.8 m lateral follow a reversing viewer. Each of four passes has 60 physics samples. Stations at most one meter apart include the proposed stopping distance `0.35v + v²/12` in meters for speed v in m/s. This assumes 350 ms reaction and 6 m/s² braking. The planned column height centers the vertical search, never supplies a hit. An earlier fixed-height pilot missed 6,164 in-range casts on changing elevations. Centering on the local plan removed these range errors.

| km/h | stop m | wheel probes | outside gate | missed sweeps within gate |
|---:|---:|---:|---:|---:|
| 0 | 0 | 960 | 0 | 0 |
| 5 | 0.65 | 1,920 | 0 | 0 |
| 15 | 2.91 | 3,840 | 0 | 0 |
| 30 | 8.70 | 9,600 | 0 | 0 |
| 50 | 20.94 | 21,120 | 0 | 0 |
| 80 | 48.93 | 48,000 | 5,016 | 0 |

**Do not authorize 80 km/h travel on this evidence.** The viewer cannot guarantee the assumed braking envelope. Even a successful sample only establishes a surface within the search interval. It says nothing about continuous drivable grade, friction, intervening sub-meter gaps or suspension. Real driving requires a swept corridor, a verified braking model and a speed cap tied to actual available support. This stage adds no vehicle controller.

## Editing during streaming

The expanded fixture adds 45 overlapping cuts in three rows while moving the viewer, with 30 nonempty native queue observations just after a brush call on the headless rerun. It checks the 16-entry history limit, both restores of every cut and a short vertical ray that must remain empty in the gap. A busy count can include the brush's own remesh. This tests coexistence with queued work without claiming simultaneous execution inside a native write.

The final headless and XWayland versions also excavated a 2 m radius cavity at (8, 9.5, −8). Separate rays from inside hit the ceiling and floor. A downward capsule sweep from above confirmed support. Measured center thickness was 0.705 m immediately after cutting and 0.706 m after each restore. The floor was at Y 7.51 m in all cases. The final graphical cut/fill observations took 13 and 19 ms, and 28 of the subsequent 45 cuts saw pending work. The probes check a particular thin roof, not all possible sub-voxel edits.

## Stage 4C.3 publication and history

The new [station and corridor queries](TRAVEL_SAFETY.md) distinguish a lower floor, a rise, water and pending support. They reuse same-column retries and never substitute nearby hits. The [forward experiment](PREDICTIVE_STREAMING.md) keeps displacement in the test rig.

A data-ready fine surface can precede the coarse destinations of a cascading edit. The editor checks every affected parent block before a stroke or history restore. The pinned data-block inspection API reports loaded with state 2. Revalidate this value and the 16-sample block exponent if the extension changes. After a direct viewer jump over 24 m require six quiet physics ticks. A normal landing already has a quiet barrier. These guards defer writes, preserve rejected history and leave the original edit bounds, save and relocation gates in place. They do not establish a universal collider revision fence. Reproduce the early-edit race with `COLD_EDIT=1 ./tests/world/contact.sh --headless`.

An uncapped v4 ground stress run reached a quiet queue at the normal harbor and then rejected every nearby floor. The queue is a work counter, and six quiet render frames may span less than one physics tick. Procedural terrain now counts at most one quiet sample per physics tick and requires six distinct ticks before rock contacts can be cached. A missing center ray after those checks holds the original request and the rock queue for up to 30 physics ticks (0.5 s at 60 Hz). Recheck the actual ray each frame and release as soon as the existing safety rules permit. Restart the wait if loading resumes. Both original wall-clock watchdogs stay in force. On expiry continue with the original safe search and shore offer. The publication test temporarily masks the terrain layer at a settled landing, confirms the saved pose remains pending and checks the restored position and rotation immediately on release. Only the test manipulates collision layers.
