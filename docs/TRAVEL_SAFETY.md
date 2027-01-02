# Travel safety

[Readiness](../production/readiness.gd) is a visit-local diagnostic. Construct it against the current terrain in the physics world, discard it on exit and evaluate on the main thread. It never loads a fallback block from disk, generates an original surface, changes a collider or moves the player. Normal walking still uses the existing next-area, step, slide and landing tests.

## Interpreting the query

Supply an expected point at foot height and a search half-span in metres to `station`. Use the previous live contact for closely spaced probes. A map can center a search but cannot establish support.

| State | Observation and response |
|---|---|
| SUPPORTED | Local LOD0 data and mesh gate, same-column vertical hit, acceptable normal, consistent nearby live SDF signs and downward footprint hit. Continue checking clearance. |
| OBSTACLE | Steep face, solid rise with higher surface, step beyond tolerance or blocked clearance. Stop or replan locally. |
| GAP | No surface in the short interval, air at its bottom and evidence of a lower floor. Treat as missing ground in the world, never bridge with nearby support. |
| WATER | Active freshwater above the hit or a submerged surface in a mapped sea cell. Require an appropriate crossing decision. |
| DATA | Requested live voxel region unavailable. Wait for data. |
| PUBLICATION | Data present but mesh gate fails, or the expected surface and live physics disagree. Wait and recheck. |
| UNKNOWN | Invalid location, out of bounds, ambiguous hit, failed shape query, unresolved deep void or horizon exceeded. Withhold authorization. |

The labels express observations. A pending result can reflect a conservative rejection, including the edge of the requested region. No native per-collider revision is exposed. The gap test does not infer who dug a hole. A deep shaft without a lower hit stays uncertain. The ocean check cannot resolve every edited coastal enclosure. Handle water suppression, tide, bridge decks, tunnels and moving bodies separately in a future controller.

## Corridor and braking

`corridor(origin,heading,length,pedestrian)` returns the verified prefix in metres, worst sampled downhill grade, first blocking state and terrain speed limit in m/s. Scans are capped at 96 m. A 1.8 m by 0.35 m radius capsule or four 0.16 m spheres at ±1.30 m longitudinal and ±0.80 m lateral descend at intervals up to 25 cm. The footprints overlap. Between contacts a second shape sweep checks raised clearance against layers 1 and 3, including the initial overlap. Each wheel follows its own height. Clearance alone cannot detect a void. This discretization is still sensitive to sub-step features, large cross axle differences and a complete chassis between the wheels. Re-sweep the turned footprint, suspension and swept body before authorizing a vehicle. Rock activation only reaches 20 m. A terrain-only speed cannot promise distant obstacle clearance.

Use SI units. Defaults are reaction time t = 0.35 s and braking a = 6 m/s². Effective acceleration is a + 9.81 min(0, sin(atan(grade))). No uphill credit. For positive effective deceleration b the stop is vt + v²/(2b). Its inverse is sqrt((bt)² + 2bd) − bt. A nonpositive b yields no permission. These are hypotheses, without a measured tire model.

`advice` additionally reserves current speed times the next query interval. Brake above the remaining limit. Within 0.5 m/s of it withhold acceleration. Otherwise limit the next proposed speed, include any additional control latency and check the actual trajectory again. Discard the prefix immediately on an edit, route or direction change, stale generation, loss of coverage or transfer. Never coast into a pending cell, add a floor or teleport across it. Future transport must avoid entering a state in which braking is already too late. No autonomous speed control runs today.

## Developer use

In production terrain press **Shift + F3** to toggle the heading-up pedestrian strip and **F3** to close all metrics. The left dot marks the player. The horizontal scale shows the next 24 m of interest within the normal viewer request. Each square is an independent one-metre column sample. Green indicates a hit, gold missing data, violet pending publication, red a gap, peach an obstacle, blue water and grey uncertainty. The lower bar is the continuous clearance-tested prefix. White marks the assumed stop, clipped to the display. The speed is a terrain estimate only. The strip uses velocity or facing while stationary. It requests no extra terrain. Diagnostics update four times a second and can themselves cause visible spikes. Keep them closed for timing.

See [the single-viewer trial](PREDICTIVE_STREAMING.md) and [measurements](STAGE_04C3_BENCHMARKS.md).
