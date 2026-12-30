# Placement and access screens

Call `plan.access` on a completed Salish v4 plan. All distances and heights use meters. Every candidate describes initial terrain, before any player changes.

## Water approaches

The existing [coast scan](COASTLINE_GENERATION.md) floods exterior water deeper than 2.5 m and farther than 20 m from shore. A candidate center requires at least 44 m clearance and 4 m depth. The landing is 20–36 m inland, at least 2 m high, with an inland clearance probe, a wet intermediate point and at least nine of 16 sheltered bearings at 160 or 320 m. The water center is about 104 m outward. Neighboring heights, coastal exposure and grade also constrain landings. Keep distinct candidates separated by at least 300 m between water centers.

The final hydrology check requires gradient magnitude under 0.42, flood score under 0.6 and more than 8 m from stream centers. See `plan.usable_harbors` in original candidate order. Tides, vessel turning radius, docks, channel obstructions and storm surge remain unmodeled.

## Dry ground

The access pass excludes satellite land, a 12 m shore strip and open basin cells. Its effective grade is the larger of centered slope magnitude and 0.57 times the absolute curvature proxy, plus up to 0.13 for exposed rock. A value above 0.88 stops the search. Ground scoring excludes channels, saturated wetland, fresh or stream setbacks under 16 m, ground below 2 m and exposure over 0.69. Suitability then tapers with effective grade, wetness and elevation. Farm suitability adds moisture balance, cover and shore setback. The comparison card counts all farm samples scoring at least 160/255. Large connected plots require a further footprint check.

* **Original coastal hectare.** Require principal land, slope below 12°, 40–120 m inland, cover over 1.2 m, wetness below 128/255, both setbacks at least 16 m and a full 3×3 valid neighborhood. Measure four-connected areas after this filter. The farm screen uses the same base without the 120 m limit, below 8° and 45 m elevation.
* **Waterfront opportunity.** Starting at a screened landing, expand by axial 8 m steps within a 224 m radius, allowing at most 1.52 m vertical change per step. Require the easiest grade tier and 16 m setbacks along the corridor. Count samples scoring at least 180/255 for settlement with cover over 1.2 m and at least 32 m inland. Require at least 24 counted samples within 96 m and 100 overall (0.64 ha). Separate small terraces can contribute through a continuous gentle corridor. This can include narrow links and individual cells. The area is a gross screen before building footprints or setbacks between structures.
* **Selection.** `access.terraces` holds square meters aligned with harbors. `access.villages` counts qualifying landings. Areas can overlap. The primary maximizes the earlier shelter and grade score plus up to one point for available hectares. It need not be the largest. A nonqualifying shore can still be worth exploring.

These screens suggest sites for a compact village, small ferry landing, waterfront work area or scattered homes. They cannot establish land ownership, foundation strength, usable building dimensions or safe navigation.

## Routes

`access.routes` maps target names to an ordered list of 8 m cell indices, class, horizontal length, summed absolute vertical change and crossing cell count. Targets include secondary harbors, a village, farm, orchard, meadow, ridge, bluff, valley, remote ground, summit and mountain approach when available. The village score favors inland setback, the farm favors valleys, and the orchard favors cover and drier ground. Some targets may coincide.

A four-neighbor flood expands from the primary landing in successively more permissive classes. Earlier parent chains survive each pass. Use `plan.query(p).access` for a single sample.

| Code | Interpretation | Effective grade | Maximum absolute step |
|---|---|---|---|
| 0 | Excluded or disconnected | — | — |
| 1 | Potential road corridor | below 0.21 | 1.52 m |
| 2 | Walking approach | below 0.43 | 3.44 m |
| 3 | More difficult hiking | at most 0.88 | 6.4 m |
| 4 | Channel or saturated crossing may need a bridge | at most 0.88 | 6.4 m |

The highest required tier labels each reached cell. Water crossings mark a possible problem, including seasonal beds. A broad lake blocks the graph. Tier 1 permits steep short pitches for a road and says nothing about turning radius, cut and fill, engineering grades or surface quality. The parent tree favors earlier classes. It does not minimize weighted distance or elevation change. A road-colored route can be circuitous. Isolated patches, small ledges and waterfront access need field checks.

The summit also has an independent eight-neighbor ascent search using successively larger rise limits. An optional `access.walk_in(plan)` checks the top then nearby samples within 24 or 48 horizontal meters, within 17 m of summit elevation. It rejects mapped channels, water, high exposure and sharp changes in grade before searching downhill to gentle land below 32 m. The [report](STAGE_03D_REPORT.md) separates actual capsule results from graph estimates.

## Field checks

`./islands.sh corridors --headless --fixed-fps 60` selects the lowest available route tier at least 64 m long among village, farm, orchard, valley, approach and remote targets in that order. It probes up to 25 consecutive waypoints from the primary harbor, including the starting point. At each waypoint it queries original 0.5 m voxel elevation and one-meter centered differences. It then attempts the same section with streamed collision and the player capsule, no sprint or jump. The harness stops after a low-displacement check or 90 simulated seconds. A planning cell and a contact on an interpolated triangle can disagree.

| Seed | Target | Tier | Whole route m | Total rise and fall m | First waypoints reached | Max sampled height error m |
|---|---|---:|---:|---:|---:|---:|
| 155 | Farm | 1 | 1,200 | 97.2 | 25/25 | 0.0061 |
| 158 | Village | 2 | 2,584 | 363.6 | Start rejected, 24/24 on retry from waypoint 2 | 0.0057 |
| 845530 | Village | 1 | 1,840 | 126.2 | 25/25 | 0.0052 |
| 845643 | Village | 1 | 1,136 | 81.2 | 25/25 | 0.0048 |

These four full routes list zero crossing cells. All 100 sampled points had original slope below 0.42 radians. The small height discrepancies at shared grid nodes are expected from construction. They say little about ledges between nodes. Three short 192 m approaches passed. Full-length access, the other candidates, water crossings and future road feasibility remain unverified.

The first 158 run reported 1/25 because it assumed the initial spawn was at the requested waypoint. The instrumented replay showed a fallback from (1376, 416) to (328, −1192) in horizontal coordinates, 1,919 m away. The precise failing clearance or normal check was not isolated. A second request one grid cell along the same route landed correctly and the player followed all remaining 184 m. The initial failure still counts against the approach from the harbor.
