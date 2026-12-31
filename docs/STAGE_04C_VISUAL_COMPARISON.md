# Reading the Stage 4C gallery

Start with the second row of [845305, the marked headland](rocks/headland.jpg). Follow a dotted line from the upper face down to the first shelf on the left. The corresponding slope on the right has broad oblique shoulders interrupted by shallow cuts and loose stones. The lower bluff still has a pronounced recess. The last row shows how little the grass-covered ridge changed.

Each sheet retains the entire 1600 × 900 game frame in each panel. Open the JPEG at full size to inspect the surface. These are Godot Compatibility captures with Salish lighting. Only the margins, captions, layout and compression were added outside the game.

## Matched views

The left column uses v4 with the Stage 4B.1 stone finish. The right uses v5 with the new finish and independent rocks. Both have Medium Ground Details. The chart, sun, 72° field of view and 1,024 m terrain request match. The game clock is held for each ground-detail pair. Cloud and water phases can differ across separate launches.

| Sheet | Sites and observations |
|---|---|
| [Headland and ridge](rocks/headland.jpg) | 845305 Cliff, Rock, RockEdge and Ridge. The repeating incisions disappear in the near and elevated views. A pointed summit remains in the distance. |
| [Shore, beach and lake](rocks/shore.jpg) | 845310 coastal bedrock, 845306 open beach and 845571 PondEdge. The beach approach and grass along the lake make useful controls. |
| [Steep shore](rocks/bluff.jpg) | 845306 Cliff. This extra pose replays the legacy field with geological shading disabled in the current build. The stepped strip breaks into several masses. Coarse triangular facets remain visible near sea level. |
| [Upland and excavation](rocks/upland.jpg) | 158 Summit, 845643 Summit and 158 Excavation. The smooth approaches and lake view survive. Three successive digs expose soil and stone. The round outline comes from the spherical developer brush. |

Nine of the ten shared named poses in the original capture log match exactly. RockEdge looks down from the ground at (1512, −1648). Its absolute eye height moved from 30.603 to 29.849 m to follow the new surface. The additional steep-shore view uses the same landmark camera in both builds.

## Isolating the cause

Before changing the field, the original checkout was run with debris disabled and enabled. Compare the [845305 controls](rocks/control-headland.jpg), [coast and lake controls](rocks/control-shore.jpg) and [upland controls](rocks/control-upland.jpg). The dots and ledges survive both settings.

[Mesh and lighting study](rocks/diagnosis.jpg) holds the Rock camera fixed. The left column uses production optimization. The right disables simplification. Rows show normal lighting, zero faceting and relief, the sun disabled, then a displaced viewer requesting coarser terrain. Read the [native field and collision analysis](GEOLOGICAL_CORRECTIONS.md) alongside the images.

## Walking and turning

* [Walking-height pass](rocks/walk.mp4) travels 8 m near the 845305 rock used for the collision test. The camera follows a terrain ray at 1.65 m plus a small bob. The path deliberately shows the added block. This is a camera comparison. The controller jump was tested separately on 158.
* [Camera turn](rocks/turn.mp4) follows a common 12 m lateral sweep with a yaw reversal at the headland. Compare the scalloped outline in profile and the way light picks up old joint marks.

Each clip has 96 individually rendered frame pairs at 24 fps, 3200 × 900 combined. Capture timing does not measure real-time performance. The pale stone near the end of the walk shows two unusually straight yellow-green streaks. The oblique projection can stretch lichen marks across nearly parallel faces. This remains visible in the shipped comparison.

## Field observations and library

| Sheet | What to look for |
|---|---|
| [Rock surfaces and surroundings](rocks/exposures.jpg) | Close and pulled-back pairs on 845305, 845310, 845306 and 845643. Look for lichen flecks, a rounded transition through turf, paired fractured stone and a small isolated summit stone. |
| [Erratics, talus and tidal margin](rocks/deposits.jpg) | 158. The grassy site is a sloping meadow. The rockfall group lies amid smaller debris. The elongated waterline stone is partly submerged. The two large isolated boulders are rare placements selected by size. Lengths precede deformation and burial. |
| [Under a natural shelf](rocks/overhang.jpg) | Four directions at the same eye point on 158. The last view checks the ceiling where a thin support initially allowed a protruding block. The angular fringe belongs to the terrain mesh. |
| [Gallery A](rocks/library-1.jpg) | Glacial ovals, slabs, joint blocks, keels, split stones and beds. |
| [Gallery B](rocks/library-2.jpg) | Worn, embedded, mineral-rich, erratic and talus forms, plus a close view of talus variant 2. |

[The inspection sheet](rocks/inspection.jpg) compares the same face with the geological finish disabled, Salish defaults, stronger mineral and lichen settings and the two debug views. [The verification sheet](rocks/verification.jpg) pairs a real excavation with a deliberately regular stress arrangement. The dense grid appears only in this fixture.

The 110 individual forms use the same gallery camera and lighting. Within each panel the rear row shows indices 0–4, the front 5–9. Select one in [F8](ROCK_FORMATIONS.md) to study its facets. The artificial platform allows even comparisons. Actual field placement follows terrain contacts and partial burial.

## Capture again

Keep original checkout captures in `benchmarks/c-baseline`. For a local recreation, run the first command with the new overlay disabled to supply v4 controls under `benchmarks/details`. The gallery builder prefers the archived baseline if present. Use one graphical run at a time. Python with Pillow is used for sheets and FFmpeg for paired clips.

```sh
mkdir -p benchmarks/rocks
ROCK_SHADER=0 ./tests/art.sh details 0 --disable-vsync
./tests/art.sh diagnose 0 --disable-vsync
./tests/art.sh rock_expedition 0 --disable-vsync
./tests/art.sh detail_rocks 0 --disable-vsync
./tests/rock_motion.sh
ROCK_STRESS=1 ./tests/rocks.sh --disable-vsync
python3 -B tests/rock_gallery.py
```

Raw captures and logs stay under `benchmarks/`. The selected [sheets and clips](rocks/) are excluded from engine import. The [benchmark report](STAGE_04C_BENCHMARKS.md) explains the separate walking, edit and collision tests.
