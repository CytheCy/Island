# Stage 3A planning maps

Access a completed plan through `terrain.config.plan` on procedural islands. Treat its packed arrays as immutable. Use `query(Vector2(x,z))` for sparse, nearest-sample planning data. Outside the [world](WORLD_COORDINATES.md) it returns an empty dictionary. Sample i represents (8 × (i mod 512 − 256), 8 × (floor(i / 512) − 256)) meters. Increasing row is south. Point and index helpers convert between grid and world. Mesh workers sample h and g bilinearly.

| Query key | Representation and meaning |
|---|---|
| component, ocean | Byte land. 0 exterior water, 1 principal island, 2 decorative land. Only exterior-connected water survives validation |
| distance, inland | Float32 signed approximate meters positive on land, plus positive part |
| height, depth | Float32 preliminary Y in meters and derived positive water depth |
| exposure | Byte fraction of eight open bearings at about 184 m near shore. Constant deep inland or offshore |
| cliff, beach | Float32 geological grade and its complement. Combine with coast distance and actual slope before use |
| harbor | Maximum local candidate score tapered to zero at 128 m. Full records in harbors |
| region | Stable row-major 256 m planning tile ID, 0–255. Regions are spatial addresses, independent of future biome assignments |

The chart and planning maps describe original geography. For live edits use [production queries](TERRAIN_API.md) and invalidate cached placement decisions on editor changes. Future drainage, geology, vegetation or routes can build tile summaries without requesting voxel blocks.

## Resolution choice

| Spacing | Samples | Five packed layers | RGB8 map | Mean absolute area difference vs 8 m |
|---|---:|---:|---:|---:|
| 8 m | 262,144 | 3.50 MiB | 0.75 MiB | reference grid |
| 4 m | 1,048,576 | 14 MiB | 3 MiB | 563 m² |
| 2 m | 4,194,304 | 56 MiB | 12 MiB | 554 m² |

The 8 m plan has two byte and three float channels. Byte counts use actual sample counts and storage widths. Finer rows project the same channel layout. The survey actually resampled the height field at both finer resolutions, without separately synthesizing finer geography. The worst absolute 2 m difference was 2,184 m² (under 0.05% of land). This validates integrated area, not accuracy of individual rocks. Retain 8 m for macro planning. Highest detail editing stays at 0.5 m.

Eight history entries can hold 34 MiB of packed maps and chart data. Add scratch arrays, active worker, dictionary records, texture copies, two native float images and graph acceleration structures when budgeting. The catalog also loads one thumbnail per displayed save. These totals are separate from [measured process RSS](STAGE_03A_BENCHMARKS.md).

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

See [regional fields](REGIONAL_GEOGRAPHY.md) and [map controls](GENERATION_CONTROLS.md). Address tiles remain independent of smooth geological regions.
