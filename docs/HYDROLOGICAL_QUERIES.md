# Hydrological queries

Call `terrain.config.plan.query(Vector2(x,z))` on a completed Salish v3 plan, including unloaded regions. Use meters east and south within [−2048,2048) on each axis. Outside returns an empty dictionary. Retain all [geological fields](GEOLOGICAL_QUERIES.md). The original drainage field is still a local negative gradient. Use flow_direction for routing.

| Field | Units and interpretation |
|---|---|
| flow_direction | Unit XZ vector to a D8 neighbor, zero for sink or sea |
| flow_area | Contributing area in m², includes this land cell |
| watershed | Terminal land cell index, zero offshore |
| ocean_distance | Approximate unsigned inland m, zero at sea. distance keeps the signed value |
| fresh_distance, stream_distance | Land-only four-neighbor path length in m to wet cells or any channel respectively. Infinity when unreachable |
| moisture, wetland | Normalized soil dampness and pooling suitability |
| seasonal | Boolean seasonal path at nearest 8 m sample |
| flood | 0–1 maximum of wetland suitability and a 24 m freshwater setback ramp |
| sediment, erosion | 0–1 deposition proxy and signed regional elevation change in m |
| farm_moisture, agriculture, settlement | 0–1 screening scores, meaningful only on land |
| streambed | Sparse sculpted footprint including feathered banks, 2 m lower corner |
| body_id, body_type | Positive stream number or negative sink index. Types stream, pond, pool, lake. Dry samples return zero and dry |
| water_surface, water_depth | Surface Y and positive local depth in m, NaN and zero when dry. These describe freshwater only |

Use plan.receiver, catchment, watershed, basin and channel for indexed walks. Ponds record cells, level, depth, spill and overflow. Streams record ordered cells, end, length, wet and spring. Use plan.usable_harbors in the original harbor order. The chart and macro fields use nearest 8 m estimates with up to 4 m error on either axis. Quantized wetland, sediment and moisture steps are 1/255. Feature IDs are scoped to the generated plan.

On the main thread use `terrain.freshwater.sample(p)` for current visible water after edits, and `terrain.freshwater.immersion(feet,eyes)` for vertical feet, body and camera flags along the upright walker column. Check that freshwater exists first. Use `terrain.queries.geology(p,terrain.config.plan)` for [live LOD0 support](TERRAIN_API.md). The 2 m triangle approximation omits SDF simplification and tiny ledges. Treat an edited dry mask as absence of water. No per-frame disk reads are needed. Changes to a nearby solid do not update every planning score.
