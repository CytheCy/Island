# Physical ground decoration

On a procedural visit, game/main.gd adds a single [stream](../art/details/stream.gd) to the initialized terrain after the presentation is ready. This works with an expanded plan and the existing viewer. Geography stays in island/, editing and saves in production/. The synthetic field, Stage 2A and Cedar Cove receive no stream. Game settings can disable decoration without changing the ground shader.

| Responsibility | Owner |
|---|---|
| Names, dimensions, palette, variation, burial | [Catalog](../art/details/catalog.gd) |
| Normalized procedural shapes | [Forms](../art/details/forms.gd) and [library guide](PROCEDURAL_OBJECT_LIBRARY.md) |
| Addresses, regional screening, suitability | [Distribution](../art/details/distribution.gd) and [rules](GROUND_DISTRIBUTION.md) |
| Contact, normals, material, original exposure, current water | [Support](../art/details/support.gd) and [edits](DECORATION_EDITING.md) |
| Scheduling, invalidation and F3 | [Stream](../art/details/stream.gd) and [bounds](DECORATION_STREAMING.md) |
| Dense per-variant arrays and opaque distance transition | [Batches](../art/details/batches.gd), [shader](../art/details/detail.gdshader) and [quality](DECORATION_QUALITY.md) |
| Enlarged studies and grouped samples | [Material bench](../art/ground/bench.gd), [F8](../game/art_lab.gd) |

Each accepted record carries a signed slot, catalog family, variant key, world transform, tint, reach and transient buffer index. The latter can change at any removal. Never persist it. Future authored removals can key a sparse exclusion set by world identity, decoration revision, domain and slot/family before integration. No removal set or object records are in today's checkpoints.

The material bench is a useful place to refine a family without editing the island. A later woodland pass can consume a read-only canopy, species, disturbance and age sample in the worker's site cache. Use separate candidate domains, retain the current support and moisture checks and reserve explicit budgets. Keep sparse editorial overrides and live terrain changes authoritative. No canopy inference or tree generation is active.
