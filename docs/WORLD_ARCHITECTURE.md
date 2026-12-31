# Populated world boundaries

Stage 4C.1 is a feasibility experiment. Only the [lab](WORLD_BENCHMARK_LAB.md) runs its new code. The following production interfaces are proposals.

## Ownership today

* [Salish](ISLAND_CHARACTER.md) resolves seeds, settings and the accepted attempt. V5 adds [native bedrock](GEOLOGICAL_CORRECTIONS.md) after v4 planning. An expanded 512² map, drainage, water and access data describe initial conditions. Browser history can compact and expand plans. Sampling them cannot reveal a dug tunnel.
* [Production terrain](PRODUCTION_TERRAIN.md) owns the 0.5 m SDF, material channels, Transvoxel and clipboxes. Its editor, live queries and collision are authoritative after edits. Scripts must respect the half-open [bounds](WORLD_COORDINATES.md), including the finite vertical range. The ocean plane, sparse freshwater mesh and visual mainland have different owners and semantics.
* The [presentation](SHADER_ARCHITECTURE.md) applies shared textures, per-block transitions and palette controls. Preserve packed IDs and weights, transition displacement, the original shader path and the material versus physical object distinction. Changing visual quality must preserve interaction and saved identity.
* The production launcher in game/main.gd currently wires terrain, UI, style, player, water, details and rocks. A global singleton for each new feature would extend this lifetime coupling. Add a visit-scoped context before adding persistent actors. Shut it down before replacing the terrain. Keep test-only dependencies dynamically loaded.

## Proposed flow

One immutable island description plus a committed revision opens a visit. A [registry](ENTITY_ARCHITECTURE.md) resolves stable IDs. [Clock events](WORLD_TIME.md) advance intent and ownership even outside resident cells. A [spatial service](WORLD_STREAMING.md) provides interest, priorities and revision checks. Each consumer owns its implementation, resources and teardown. Presenters borrow temporary scene nodes, meshes, audio voices and collision. [Simulation levels](SIMULATION_LOD.md) and rendering quality vary independently.

Publish committed commands in tick order. Use explicit read snapshots for background planning and bounded result queues for main-thread application. Reject stale world, region, entity or route revisions. Never retain a scene reference in saved state. One [checkpoint barrier](WORLD_PERSISTENCE_PLAN.md) captures a consistent cut across actors, events, environmental state and modified blocks.

Adopt the interfaces incrementally. Keep the existing native stream, player gate, compatibility renderer, generator dispatch, recipe schema, and independent test worlds. A changed base field requires a new generator path. New object populations need separate domains and versions. Compare new work against [the same host and workload](STAGE_04C1_BENCHMARKS.md) and both [time](PERFORMANCE_BUDGETS.md) and [memory](MEMORY_BUDGETS.md) ceilings.
