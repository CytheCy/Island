# World Benchmark Lab

Use the [normal Linux setup](../README.md) including the pinned extension. Python 3.11+ with standard sqlite3 is only a developer harness. Run from the checkout. No personal data directory is needed. Each launch uses a temporary XDG home. The launcher rejects unsupported settings, limits run length and polls process RSS. Stop with Ctrl+C. Never run graphical tests concurrently.

```sh
python3 tests/world/lab.py test
python3 tests/world/storage.py
python3 tests/world/lab.py D --seconds 15 --off --capture
python3 tests/world/lab.py G speed=80 checkpoint=10 --seconds 30
python3 tests/world/lab.py E people=40 moving=0 animation=0 --cycles 2
./tests/world/matrix.sh cases
./tests/world/matrix.sh controls
./tests/world/matrix.sh speeds
SIZE=1920x1080 ./tests/world/matrix.sh display
./tests/world/matrix.sh endurance
python3 tests/world/summary.py benchmarks/world/*.jsonl
```

`DURATION` overrides the 15 second matrix intervals except endurance. VSync is requested unless `--off`. Use `--renderer gl_compatibility|mobile|forward_plus`, `--wayland`, `--fullscreen`, `--size 1600x900|1920x1080|2880x1800`, `--seconds 1..1800`, `--cycles 1..5`. Confirm actual size, sync and renderer in the log. Use equal conditions for comparisons.

## Controls

[Defaults and hard limits](../tests/world/lab.py) are per process. Supply integer key=value arguments. Zero disables the corresponding workload where meaningful. Set active counts no higher than totals.

| Keys | Meaning |
|---|---|
| trees, plants, crops | Equivalent totals spread over 5 km² for streamed 32 m placement jobs |
| foliage, ground | Submitted tree count and small opaque ground boxes, independent of region generation |
| buildings, interior, objects, lights | Nearby shell count, furnishing nodes, persistent household rows and local lights |
| humans, animals, robots, vehicles, boats | Mobile record counts |
| people, herd, machines, traffic, vessels | Pinned IDs and synthetic representation counts |
| hz, nav, animation | Full ticks/s, route requests/s, skeletal pose updates/s |
| platform | Force an empty staging floor when all static meshes are disabled |
| skin, moving, shadows, cutout | 0/1 skinning, visual movement, additional casters and foliage discard |
| view, density | Native viewer request 1024 or 2048 m, fixture packing 25–300% |
| speed, checkpoint | Horizontal route speed in km/h, seconds between synchronous fixture round trips |
| rss | Process cutoff MiB, default 1536. Separate from production planning budgets. |

## What is exercised

All cases generate Salish v5 seed 158 with the normal production environment, Medium, full scale and one viewer. After landing the walker is frozen. Except G the fixture faces seaward at the landing and the camera pans slightly. A has no population work. Synthetic props use a local platform for predictable coverage and may intersect terrain or one another. F lowers the eye and G follows the route. These camera and occlusion differences affect total frame cost.

* **B** submits 1200 trunks, two crown meshes selected at 38 m and 12,000 ground boxes. Double-sided ellipsoids have 24 segments and 14 rings near, 8 and 4 far. A procedural fragment pattern, optional discard and vertex sway approximate foliage coverage. Stems and near crowns can cast shadows. The opaque control retains the same geometry. No textures, branch topology or real canopy LOD.
* **C** adds six shells, 4000 crop-like pieces, 24 animals, five people, four vehicles and four machines. **D** has 30 shells and 25/10/10/15 people/animals/robots/vehicles. **E** has 50 shells, 60 people, 20 robots, 30 vehicles and ten boat boxes with the normal ocean. Each shell uses subdivided walls, a roof and three window slabs. No batching of shells, navigation interiors or real reflections.
* **F** has eight exterior proxies, three partitioned bays, a ceiling, 400 individual boxes, six people, four vehicles and four local lights. The first light can cast shadows. Furnishing rows have no behavior.
* **G** carries a moving group along the 8 m Village route and reverses at its ends. The camera rig follows planned elevations, probes current ground and local meshing every interval and can keep moving through failures. The separate delivery box projects onto live terrain. The fixture does not steer the player or simulate tires. Checkpoints serialize two registries, clock, delivery and tick to a private file and immediately restore. They exercise transient rebuild costs.
* **H** holds upper mobile and household counts. The matrix increases people, machines, animals, traffic and trees together. It bounds stress before memory pressure. Compare with single-variable runs to isolate causes.

People are shared capsule meshes with per-instance two-bone weighted skin and procedural upper pose. Other movers are shared rigid boxes. Motion is sinusoidal transform work, independent of logical route state. No crowd avoidance, facial rigs, animation trees, vehicle solver or real AI. Spatial bins exercise additional records independently. Static object rows are stored separately from actor updates.

## Evidence

Ignored `benchmarks/world/` contains stdout, optional pre-sample JPGs and JSONL. The first row gives exact arguments. Linux process, AC, package temperature and deduplicated DRM render counters are sampled every second. Engine traces follow at five-second intervals, then nearest-rank statistics and shutdown counters. Native arrays give mesh blocks, data blocks, queued jobs and used pool MiB. Detail arrays give queued cells, pending jobs, cumulative integration and peak µs. Rock arrays give backlog, placement and peak µs. Bands run from full to abstract. Active is logical full-rate count.

The summary uses OS samples inside the timed window only. CPU percentages are per logical core. Render percentage is client render-engine time divided by elapsed time. It includes all passes. Process and physics monitors are sampled Godot statistics. Main µs covers only timed lab work, including simulation, animation, motion and probes. Simulation includes scheduled work, navigation, placement dispatch and checkpoints. Draws and primitives are whole-scene counters. Frame percentiles include waits and trace overhead. [Benchmarks](STAGE_04C1_BENCHMARKS.md) describe the measured subset.

## Stage 4C.2

See [the portable comparison and additional cases](STAGE_04C2_BENCHMARKS.md). Only `explore` accepts up to 7,200 seconds per visit. It uses planned land strips and a developer camera. The first visit uses 158, subsequent visits use 845305, 845530, 845571 and 845643. The `render` case uses fixed frame counts and a private process, independent of the seconds option. Ground probes count every raw center miss before trying shorter same-column segments. The trace additionally reports [request lifetimes](STREAMING_OPTIMIZATION.md). The launcher keeps diagnostic images and timing logs under the ignored benchmark directory.

## Stage 4C.3

[Run the matrix](STAGE_04C3_BENCHMARKS.md) for 30-entry retention, paired shader captures, measured render timings and matched G50 pacing. Use the dedicated [forward travel fixture](PREDICTIVE_STREAMING.md) for single-viewer pressure and [swept support](TRAVEL_SAFETY.md). These cameras can cross unverified ground. Their paths never represent sanctioned gameplay motion.
