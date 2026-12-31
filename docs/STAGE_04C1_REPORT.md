# Island · Stage 4C.1 feasibility review

## Decision

**Keep the 5 km² island, 4096 m square planning domain, 0.5 m editable field, existing viewer and Compatibility renderer.** The architecture is a reasonable base for a populated world if detailed work stays local and authoritative state survives without scenes. The current implementation does **not** demonstrate finished-game performance. The development laptop already misses the Medium 60 Hz target on natural terrain. A change of engine, voxel spacing, art direction or viewing distance is unsupported by this evidence.

[Measurements and limitations](STAGE_04C1_BENCHMARKS.md) · [Run the lab](WORLD_BENCHMARK_LAB.md) · [Ownership and contracts](WORLD_ARCHITECTURE.md) · [Roadmap](LONG_TERM_ROADMAP.md)

## Local evidence

The current machine is a Lenovo 81CT, i5-8250U, UHD 620, 7.5 GiB shared RAM, Fedora 45 KDE, Mesa 26.3.3, 1920 × 1080 at 60 Hz, AC balanced. Godot 4.8 stable and the pinned Linux Voxel Tools build ran the existing Stage 4C five-view benchmark. Medium 1600 × 900 gave 45.47 FPS uncapped and 43.55 synchronized. Fullscreen 1920 × 1080 reached 34.25 FPS uncapped. The historical 155U throughput is a separate reference. Retest that computer before setting production limits.

The lab's short uncapped A–F harbor and interior trials averaged 54.51, 47.95, 93.73, 94.14, 81.38 and 50.48 FPS. The empty stage reached 99.13 FPS because it covers much of the shaded beach. Camera coverage differs. These figures compare complete scenarios. G completed 30 minutes with VSync requested at 50 km/h, 42.87 FPS, 21.29/34.59/42.93 ms p50/p95/p99, 274.32 ms maximum, 202 intervals over 50 ms. H fell from 79.98 to 69.26 to 54.59 FPS with 130, 245 and 475 moving proxies. Only the first H step met the 16.67 ms p95 goal.

### Where the limits arise

* **CPU.** V5 native field probes cost 26.18 ms versus v4's 15.13 ms, with 2.58 ms v5 hybrid meshing. These are worker-sized units. Main-thread integration, contact queries, first hulls and checkpoint materialization can exceed a frame. At 50k rows even the simple all-row tick cost 16.50 ms, broad promotion 20.92 ms and full restore 33.46 ms. A 64-row tick took 21 µs. The long run used about three cores, 54% of one core on the main thread, and 0.50 ms/frame for the added lab work. Real AI, animation graphs, avoidance and vehicle physics could dominate.
* **Rendering.** UHD 620 render-engine occupancy was about 93–95% on A–D and 83% during G. Coverage, layered leaves, shadow passes, interior draws, many dynamic lights, rain, glass, water and skinning must be measured together. F reached 1862 draws with primitive furnishings. Removing its local lights and shadow caster raised throughput from 50.48 to 93.38 FPS. E held 81.38 FPS on Compatibility versus 37.47 Mobile and 53.58 Forward+. Keep Compatibility primary. Trial constrained shadowed light lists, emissive windows and pooled headlights before revisiting night lighting. Any renderer review must check packed terrain attributes, transitions, shadows, depth, water, shader variants, export, energy and visual parity on both laptops.
* **Memory and streaming.** G grew from 389.5 to 446.1 MiB RSS with slower late growth, up to 6095 native jobs and zero used blocks or jobs after cleanup. A repeat route cannot prove a constant footprint across unique territory. The center ray missed 1237 times with zero unmeshed checks. Nearby offsets recovered all 22 misses in the separate speed series. Do not authorize ungated vehicle motion. The original movement and relocation safety checks remain essential.
* **Storage.** A single digest of 132 MiB took 368 ms and the 29 synthetic save/reload cycles in G averaged 35.4 ms. Frame-path whole-database work is unsuitable for frequent autosaves. The current explicit checkpoint remains intact.

## Provisional capacity and allocation

The largest tested **record-only** case was 50,000 mobile-style rows. The largest combined fixture had **5150 mobile records plus 100,000 household records** and 475 submitted movers. It did not sustain 60 FPS. No upper bound on fully intelligent inhabitants was established. The first H step with 130 simple proxies is a useful test gate, not a production actor budget.

Start near 50,000 generated trees, 300,000 smaller plant placements, 150 buildings, 300 residents, 500 animals, 100 robots, 150 road vehicles, 30 boats, 10,000 household rows and 100,000 crop sites. Test 12–25 detailed people, 10–24 animals, 4–10 machines, 4–15 moving road vehicles with 1–4 physical, and up to ten visible boats. Validate combinations before using all caps together. [Population analysis](POPULATION_ARCHITECTURE.md) covers upper counts and land competition. Prefer analytical records, local activation and persistent exceptions to island-wide live scenes.

[Time budget](PERFORMANCE_BUDGETS.md) proposes independent 12.5 ms main and 13.3 ms graphics targets with 4.17 and 3.37 ms reserves. Keep all integration near 2 ms, AI near 1 ms and physics near 2 ms. Proposed GPU shares include 4 ms terrain, 0.6 ms ground/geology, 2 ms vegetation and 1.6 ms buildings/interiors. No exclusive GPU pass costs were measured. [Memory budget](MEMORY_BUDGETS.md) proposes 5 GiB Medium with 768 MiB reserve, 704 MiB for core terrain, collision, geology and details, 384 MiB vegetation and 640 MiB exterior/interior geometry. Keep incremental terrain below 1 GiB. Test the 3 GiB lower envelope on this shared-memory machine before committing to larger assets.

## Foundations to preserve and add

* [Streaming](WORLD_STREAMING.md) should coordinate consumer demand, scarce integration time and invalidation around one native viewer. Preserve the 8 m plan and detail cells. Trial 32 m vegetation/route patches, 64 m dynamic bins and 128 m regional summaries. Keep physics eligibility independent of graphics quality. Prioritize safety, cancel stale work, retain dirty revisions and release visit resources explicitly.
* [Entities](ENTITY_ARCHITECTURE.md) need world-scoped stable IDs, packed common state and optional tables for inventory, relationships and specialized capabilities. [Persistence](WORLD_PERSISTENCE_PLAN.md) needs a joint revision for clock, events, actors, natural overrides, water suppressions and native terrain. Preserve recipes and old generators. No external ECS is justified.
* [Clock](WORLD_TIME.md) and [simulation](SIMULATION_LOD.md) can start at 20 Hz nearby, 1 Hz reduced, 0.2 Hz regional, one update per 15 s distant and events only beyond interest. Use category-specific radii, hysteresis, explicit pins and chronological catch-up. Keep residents, animal herds and robot jobs as optional behavior modules over common movement and activity records.
* [Navigation](NAVIGATION_ARCHITECTURE.md) should combine a versioned regional graph, mode-specific transportation networks and local streamed navigation with portal links. Rebuild affected corridors only. [Vehicles](VEHICLE_ARCHITECTURE.md) advance by timestamps, lane and intersection reservations, then local physical control. Validate braking distance against actual collision ahead.
* [Buildings](BUILDING_ARCHITECTURE_PLAN.md) need independent seeds, durable layouts, shell LOD and room visibility through windows and doors. Stream occupied rooms, possessions and navigation independently of the exterior. Reserve architectural art for its own phase.

## Priorities before more art

Rank reflects observed risk and expected usefulness. Benefit is a hypothesis until measured with matched controls.

| Rank | Evidence and proposed isolation | Expected benefit | Effort | Architecture / compatibility risk |
|---|---|---|---|---|
| 1 | Reproduce recurring ground misses at exact block edges with wheel, capsule and edited-seam tests. Check support ahead before speed promotion. | High safety value for all travel | Medium | Low for probes, high for collider changes |
| 2 | Trace completion bursts and per-candidate main work. G saw 58.7 ms detail and 19.5 ms rock slices. Split first-use hull and mesh work, bound candidate commits, time arrivals and skip repeat unsupported high-flight work. | High for stalls, placement and future vegetation | Medium | Medium / low if identities and collision remain invariant |
| 3 | Profile native noise, map lookups and uniform-block rejection. V5 cost 73% more per probe. Verify raw channel equality, every generator and save before any optimization. | High for cold relocation and fast travel | High | High / high |
| 4 | Isolate terrain fill, cutout coverage, shadows and lit interior submissions. Batch repeated opaque modules spatially, measure skin and material variants and warm only observed cold shader paths. | High on integrated GPUs | Medium | Medium / medium |
| 5 | Stagger large region transitions and move snapshot preparation off the frame path. Rehearse interruption and rollback. | High for large populations and saves | High | High / high |
| 6 | Instrument first preview, global quiet waits and retained caches after many distinct visits. Defer independent distant boulder work pending reliable support. | Medium for entry, relocation and memory | Medium | Low for instrumentation, high for changed gates |

## Changes and limits

The only game change is a dynamically loaded developer dispatch in game/main.gd. [Tests and prototypes](../tests/world/) add a bounded placement worker, edit batch contract, packed registry and bins, clock heap, five simulation bands, projected delivery, existing-corridor graph, proxy renderer, traversal, round trips, diagnostics and SQLite sensitivity probe. The existing art fixture now allows up to 4800 frames for its tenfold-density stress case after a 2400-frame timeout. Other waits and gameplay behavior remain unchanged. No new runtime dependency, map, save change, final asset or Stage 4D work.

Separate review is needed for production world-service adoption, new native code or dependencies, event and database schema changes, migrations, altered generator output, renderer migration or collision policy changes. Do not introduce a global manager. Establish the small spatial, identity and revision contracts before persistent ecology or settlements.

## Verification

The [benchmark log summary](STAGE_04C1_BENCHMARKS.md) includes all eight scenarios, five speeds, matched renderer comparisons, Linux telemetry, long-run stability, the failed first stress attempt and successful rerun. Headless [lab checks](../tests/world/check.gd) passed including movement through signed boundaries, pinning, transient levels, stable references, event ordering and cancellation, deterministic replay, coalesced edits, stale worker disposal, route progress and repeated save/restore. A follow-up assertion checks promotion counts across checkpoint restores. Two full graphical lab visits in one Wayland process released their temporary nodes, registries and native jobs.

Cedar Cove smoke and settings, production write/read, ground-detail and rock write/read passed headlessly. Graphical smoke, settings and production write/read passed. The additional uncapped rock write timed out after the first landing. Both graphical rock processes passed on a separate 24 FPS capped rerun. Uncapped relocation remains unresolved. The test harness uses disposable data homes for all island writes. Menu, settings, pause, shore and lab captures were inspected. No generation, recipe, checkpoint, shader, player, physics or world-setting file changed. Prior surveys, every legacy visual gallery, personal saves and the 155U were outside this rerun.

**Next, run a focused streaming and collision investigation on both machines.** Repeat matched routes with true controller and wheel footprints, more seeds, CPU and GPU pass captures, queue ages and live unique memory, hot and cold loads, then test real foliage, full rigs, crowd avoidance, local navigation rebuilds, light-heavy night interiors, weather, audio and large dirty worlds. Include multi-hour unique exploration, a populated settlement endurance pass, repeated save failure and migration tests before capacity commitments. The [dependency roadmap](LONG_TERM_ROADMAP.md) keeps architectural art and later gameplay separate.
