# Navigation and invalidation

[Access](../island/access.gd) expands four-connected 8 m cells in progressively more permissive classes. Parent chains prioritize easier approaches but can be circuitous. [Settlement and harbor screens](PLACEMENT_SUITABILITY.md) estimate opportunities. A mapped crossing can still require a bridge. Stage 4C found two missing ascents among 450 default and held-out cases and 68 failures to reach the exact summit from the primary harbor. The map cannot guarantee collision, grade between samples, turning space or a navigable door.

## Proposed hierarchy

1. Use a compact graph of settlement, farm, pass and harbor portals. Cache costs per mode and revision, with shared reverse trees for popular destinations. Preserve disconnected components and an explicit unreachable result.
2. Build directed road lane, intersection, trail, ferry and water graphs. Encode turn costs, rights of way, bridge clearances, parking, tides or depth and transfer schedules. Pedestrians and bicycles use different crossing permissions. Cars and trucks need different turning envelopes. Boats need draft, ferries berths and timetables.
3. Activate Godot navigation regions for nearby walkable surfaces. Separate stacked floors, tunnel levels, stairs, doors and links. Test agent radius, headroom, step, slope and water constraints per locomotion profile. Wheeled robots need ramps and smaller steps than walking robots. Wildlife can use habitat costs, domestic animals fences and gates. Limit avoidance agents to imminent encounters. Physics remains the final authority.

Queue by safety, approach time and age. Coalesce duplicate routes, limit request rate and per-frame application time. Run independent searches on immutable worker graphs or use incremental frontiers across frames for long routes. Keep each mutable graph single-owner. Key results by mode, goal, region revisions and door permissions. On edit dirty overlapping tiles plus clearance margin and update only their portal edges. Reject stale results, retain valid prefixes and reconnect affected legs. Benchmark tile rebuild, synchronization and local avoidance before choosing region sizes.

[Lab graph](../tests/world/routes.gd) unions existing named route edges, using cell IDs and actual planar positions in AStar2D. It cycles primary-to-destination searches without a cache. This is a small parent-tree graph with few alternatives. It excludes baking, dynamic costs, crowds and engineered networks. [Timing](STAGE_04C1_BENCHMARKS.md) cannot certify island-wide pathfinding throughput.
