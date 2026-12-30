# Salish v3 hydrology

Start a new island or call `generate(world_seed, values)` on a fresh `island/hydrology.gd` instance. Set optional integer coast_seed, geo_seed and hydro_seed before starting the worker. A blank key follows the world key. In **Advanced tendencies → Water**, **New water** rerolls the water key while keeping the other two inputs. Generate applies sliders. Reset from the Coast tab. Inputs are empty or 22 finite numbers, each −1 for automatic or a fraction from zero through one. Store resolved settings. The first 16 keep the [geological meaning](GEOLOGICAL_GENERATION.md).

| Index | Independent key | Effect when increased |
|---|---|---|
|16|moisture|Higher rain, more perennial supply|
|17|streams|Lower channel initiation threshold, more selected paths|
|18|retention|Higher pond levels and retention limit|
|19|wetlands|Greater saturation on sheltered flat ground|
|20|erosion|More runoff incision and deposition|
|21|weathering|Stronger curvature relaxation|

World.derive uses the water key and each domain at index zero. Moisture and erosion use independent index-one noise fields. Slider overrides do not advance shared random state. Different geological forms can yield very different results at identical water settings.

## Pipeline

1. Generate a complete v2 plan with its original coastline checks, uplift, grade, approach, harbors and views. Defer the chart. Keep accepted masks immutable when reusing a browser proposal.
2. Estimate [rain](SOIL_MOISTURE.md), route potential [drainage](DRAINAGE.md), apply one [erosion](EROSION.md) pass and route again. Classify basins, choose channels, propagate proximity, develop soil and score [wetlands](WETLANDS.md).
3. Build the [sparse bed and water samples](FRESHWATER.md), check harbor setback and grade, append inspection sites and draw the chart. The browser joins obsolete workers and drops cancelled results. Checks between stages bound cancellation granularity. A single synchronous pass can delay cancellation.
4. On entry, create graph textures and grouped meshes. A plan needs no resident voxel chunks for [regional queries](HYDROLOGICAL_QUERIES.md). The native extension still builds 0.5 m editable SDF terrain with clipboxes, Transvoxel and collision at LOD0. All grids have fixed extents independent of travel. No per-chunk watershed work occurs.

The active plan uses packed numeric arrays for regional fields and dictionaries for limited water geometry. Inactive history entries compress their extra regional fields with Zstandard and release the water grid. Previous and Next restore those fields and rebuild the sparse grid synchronously. The chart and geological maps remain available. History holds at most eight plans.

Salish v1 and v2 dispatch separately. The restore worker reads the stored version and settings length before rebuilding. Version 3 adds hydro_seed to the generation summary and a checksummed mask to the existing checkpoint. No automatic migration. See [save format](TERRAIN_SAVE_FORMAT.md) and [measurements](STAGE_03C_BENCHMARKS.md).

## Stage 3D

The v3 algorithm above is retained for its saves. [V4](ISLAND_CHARACTER.md) adds local multi-sink spill search, independent pond and lake controls, branched supply, stronger wetland contrast and a temporary erosion routing filter.
