# Entity data and presentation

Proposed key is (island UUID, domain, durable ID). Generated features use generator/domain revision plus signed source slot and ordinal. Spawned entities use an incrementing 64-bit ID with a persisted high-water mark. Never recycle deleted IDs. Keep a tombstone for removed natural objects. Distinguish immutable source address from current region membership. A move updates both bins and ownership records atomically.

| Representation | Use and cost |
|---|---|
| Node or scene | Active physics, interaction, animation and sound. Transform propagation, registration and callbacks make permanent nodes expensive. Pool by archetype with a hard cap and reset references on return. |
| Godot Resource | Shared mesh, rig, species, building kit or behavior definition. Avoid mutable state shared accidentally across instances. |
| Lightweight record | Sparse overrides and uncommon relationships. Dictionaries simplify evolution but add allocation and lookup overhead. |
| Packed columns | Frequent transforms, type, owner, state and tick lanes. Compact snapshots and linear scans. Rebuild spatial and ID indexes after restore. |
| Optional components | Route, inventory, relationships, occupancy, appearance and history tables keyed by ID. Attach only relevant data. |
| ECS or native store | Consider if profiling identifies iteration or serialization as a limiting cost at real densities. Require evidence before accepting new bindings, build, migration and lifecycle complexity. |

[Registry](../tests/world/registry.gd) uses implicit append-only ID = row + 1 within each test namespace. It packs Vector3, yaw, kind, state and owner, separately stores relationships, change marks and pins, and rebuilds signed bins. Snapshot format 1 is a trusted Godot Variant fixture. Simulation levels, scene handles and MultiMesh slots are transient. The lab tests order-preserving restore. General deletion or compaction would require explicit IDs, generation checks and an ID-to-row map.

Production orientation should include rotation convention and full orientation where needed. Keep owner, container and spatial parent distinct. Store room-local transforms for possessions and interior modifications. Version the transform basis and building layout. Use reverse indexes for transfer, deletion and path invalidation. Never let an unloading visual own the only copy of an assignment.
