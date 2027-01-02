# Development after 4C.3

## Permanent priorities

Build toward an inhabited, editable San Juan island with approximately 5 km² of land. The minimum gaming machine is an ASUS Zenbook, Core Ultra 7 155U, integrated Intel MTL, approximately 30 GiB shared RAM, Fedora KDE. Aim for consistently paced 60 FPS at 1600 × 900 Medium, 100% scale, Compatibility. Use the Fedora KDE Lenovo 81CT (i5-8250U, UHD 620, 7.5 GiB) for development, regressions and relative profiling. Its speed and memory do not constrain art, simulation or production budgets. No dedicated Performance tier.

Treat Medium as the reference. Scale High and eventually Ultra on more capable GPUs with denser decorative planting, farther detail, lighting, shadows and better water as those features become available. Keep gameplay and saved world identity independent of presentation. Preserve user control. See [4C.3 findings](STAGE_04C3_REPORT.md), [graphics integration](GRAPHICS_SCALABILITY.md) and [resource budgets](PERFORMANCE_BUDGETS.md).

## Dependency order

1. **Stage 4D decision.** Stage 4C.3 recommends proceeding to environmental art. Retain the correctness gate in the stage report. Continue contact, edit and performance regression checks alongside environmental work. Keep high-speed motion disabled pending a swept braking envelope on real routes. Retain the single centered viewer for walkers. Investigate native graph compilation separately. No further stage has been implemented here.
2. **World foundations.** Establish island-scoped IDs, versioned sparse overrides, edit revisions, resource accounting, cancellation, deterministic time and checkpoint recovery tests before persistent removals or ownership. Add world management, backups and version-aware catalogs. Preserve existing islands.
3. **Environment.** Layer biomes, moisture and disturbance summaries over immutable planning data. Develop procedural trees, canopy LOD, ground vegetation and agricultural potential. Measure alpha coverage, seasons, day/night, weather, water response and environmental audio with bounded light and voice counts.
4. **Land use and transport.** Plan settlements, farms, harbors and protected corridors together. Validate grade, footprint, clearance and crossings. Develop road and trail geometry, bridges, docks, parking and navigation portals. Establish field and crop persistence. Reserve parcels and entrance interfaces before final buildings.
5. **Dedicated architecture phase.** Develop individually generated buildings, foundations, roofs and façades with their own visual review. Then interiors, circulation, room visibility, furniture, appliances, lighting, possessions and local navigation. Gate on doorway transitions and occupied streets at night.
6. **Population.** Integrate persistent entities, character generation, modular appearance and animation. Validate one continuous remote-to-local activity before expanding NPC behavior, animals and robots. Introduce wheeled vehicles, traffic, delivery, boats and ferries on tested networks. Verify passenger, cargo and ownership consistency after unload.
7. **Persistent activities.** Layer workplaces, businesses, agriculture, construction, schedules, economy, social simulation and personal histories on durable events. Test time skips, conflicts, edits and recovery under sustained use.
8. **Release.** Repeat the populated matrix with real assets, multiple islands, migration archives, long travel and low-memory systems. Complete optimization, renderer fallback, accessibility, packaging, notices, clean installations and distribution.

At each gate compare matched local baselines and verify the original target separately. Escalate changes to native dependencies, renderer, save protocol or production orchestration for explicit review.
