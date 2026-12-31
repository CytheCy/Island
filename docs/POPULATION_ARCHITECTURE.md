# Population and ecological capacity

These are design envelopes for 500 ha. Use the lower column for the first integrated slice and reserve upper loads for repeated stress tests. [Measurements](STAGE_04C1_BENCHMARKS.md) establish costs only for the specified proxies.

| Category | Lower | Upper | Proposed first active or visible allowance |
|---|---:|---:|---|
| Trees | 50,000 | 150,000 | Trial 300 nearby crowns, then 1200 in dense stands |
| Other plant placements | 300,000 | 3,000,000 | Trial 4000–12000 batched pieces |
| Buildings | 150 | 400 | 6 rural or 30 village shells, one occupied interior |
| Residents | 300 | 1000 | 12–25 detailed nearby |
| Road vehicles | 150 | 500 | 4–15 moving, 1–4 physical |
| Robots | 100 | 500 | 4–10 local |
| Animals | 500 | 3000 | 10–24 local |
| Boats | 30 | 150 | 0–10 visible, few physical |
| Household items | 10,000 | 100,000 | 100–400 visible, only reachable items interactive |
| Crops | 100,000 | 300,000 | Growth by plot, local plant instances |

An average 100–300 trees/ha becomes 250–750 per wooded hectare at 40% forest cover, about 6.3–3.7 m square spacing. At the upper end 400 lots of 600 m² use 24 ha before roads, yards beyond the lots or public space. A thousand residents imply 200/km² and 2.5 people per building including nonresidential uses. At 0.5 m² per crop, 300,000 plants require 15 ha before paths. The [survey](STAGE_04C_REPORT.md) averages about 129 potential agricultural hectares and 13 screened harbors on default maps. Suitable cells may overlap or lack contiguous, accessible land. Check parcel and habitat competition, winter forage and navigable berths before treating counts as plausible.

## Distinct populations

Generated totals include untouched placements. Persist identities, durable assignments and exceptions. Load regional records and nearby resources. Cull to visible instances. Simulate important offscreen events and nearby decision makers. Enable detailed interaction for the small reachable subset. Counts need not be nested by visibility. H creates 5150 mobile records and 100,000 object rows. Its building count controls nearby shells. Plant totals drive density in streamed cells rather than allocating the whole island. Neither stress case builds a complete settlement database.

## Vegetation

Keep the [detail](GROUND_DECORATION.md) candidate, support and sparse removal pattern. Canopy, age and disturbance summaries should feed local floor litter and fallen logs. Use species and branching libraries with per-tree seed, height, age, wind phase and seasonal tint. Rebuild only changed growth cohorts. Use spatial MultiMeshes per species and mesh LOD, near trunk collision, simplified branch clusters, then impostors and distant canopy tiles. Preserve tree gaps after removals. Compare opaque masses to tight alpha-tested cards, trim empty coverage, mip-filter cutouts and restrict shadow and wind work by projected size. Large batches sacrifice per-tree culling. The pebble stress case does not exercise overlapping foliage.

## Inhabitants

Share ID, pose, locomotion profile, event access and temporary representation pools. Residents add appearance, age, modular clothing, home, employer, occupation, schedule, destination, possessions, history and sparse social edges. Share skeletons and clips, budget pose cadence by screen size, interpolate and use distant impostors. Return resources after resetting pose, skin, ownership links and signals.

Animals attach herd or flock membership, local neighbor bins, feeding, resting, territory and habitat modules. Use aggregate regional births and movement where individuals need no identity. Robots attach tool capability, access, cargo, assignment, charging and maintenance modules. Share route scheduling with people and [vehicles](VEHICLE_ARCHITECTURE.md). Avoid adding human social or wardrobe data to every autonomous machine.
