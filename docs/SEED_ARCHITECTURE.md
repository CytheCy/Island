# Seed architecture

World.key is a signed integer stored losslessly in the checkpoint. The developer selector accepts signed 32-bit values. World.derive(system, index = 0) hashes the UTF-8 decimal key, domain name and decimal index separated by forward slashes. Read the first eight SHA-256 hex digits as an unsigned 32-bit value. There is no shared random cursor or dependence on list order. Use stable integer object addresses for the index, independent of load order.

Reserved names are shape, elevation, geology, coastline, erosion, moisture, temperature, soil, forest, tree, vegetation, rocks, agriculture, roads, settlements and decoration. Only elevation drives the synthetic graph. That test uses a 16-bit phase, so distinct keys can produce the same landscape. Derived values also have finite width and should never identify save directories.

The graph is a pure function of sample coordinates and phase. Native workers share the compiled graph. Tests compare buffers in different generation orders and check a fresh process against persisted edits. Cross-platform floating-point identity is unverified. Bump World.GENERATOR for field or seed interpretation changes and World.VERSION for configuration changes. Preserve previous generators or migrate backed-up copies before accepting old worlds.

The [Stage 3A generator](ISLAND_GENERATION.md) uses shape, coastline, rocks, elevation and geology. Island-specific changes bump World.ISLAND_VERSION independently of World.GENERATOR. The same key can have multiple configurations and multiple independent save identifiers.

[Salish v2](GEOLOGICAL_GENERATION.md) feeds coast_seed to the entire v1 coast acceptance procedure, including its own original grade and harbor inputs. A separate World keyed by geo_seed derives the regional controls from geology indices 1–9, the layout RNG from geology 0, the warp from elevation 0 and the rock grain from rocks 0. The same geology seed on a new coast preserves tendencies and draws where possible. Actual anchor candidates, fold placement, strike and clipping depend on the coast.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

The fourth key in [Salish v4](ISLAND_CHARACTER.md) selects shared biases. Individual trait draws use the relevant coast, geology or water key. Storing all four keys and the 34 resolved values reproduces the proposal inputs. Keep the original world key and accepted attempt. [Locks](GENERATION_LOCKS.md) are recipe metadata.

## Stage 4A.1

The display-only domain `World.derive("art/mainland")` supplies the independent [horizon profile](DISTANT_MAINLAND.md). It consumes no generation random draws and adds no field to the recipe or manifest.

## Salish v5

The native field uses the geological key with `rocks` indices 1, 2 and 3. [Loose masses](BOULDER_DISTRIBUTION.md) use the world key, `rocks` and the geology key as index. Signed slots seed independent draws. The accepted coast, district map, water graph and character draws are inherited unchanged. Gallery variants use their own fixed keys.
