# Stage 3A island generation

`salish` version 1 lives in island/. Use the pinned Godot 4.8 Linux build and the production extension. The plan itself also runs without voxel classes. The Lab, Cedar Cove and synthetic v2 retain their own inputs and sizes.

## Rebuilding a base

Create a fresh `island/plan.gd` object. Call `generate(key, overrides)` once on a worker. Read `error` on failure and discard partially computed data. An empty array selects automatic values. Otherwise provide seven numbers, each −1 for automatic or 0 through 1. The UI takes signed 32-bit seeds. Supply the resolved `settings` to reproduce a preview. The accepted attempt and its actual values are in `info`. Avoid reusing the adjusted tendencies as inputs since that would apply the retry policy twice.

| Input in order | Increasing the value |
|---|---|
| Elongation | Extends the spine from 22 to 38 scratch units and reduces typical radius from 34 to 22 |
| Complexity | Raises the amplitude of a four-octave shoreline perturbation |
| Bays | Adds up to nine more cuts to the initial two |
| Peninsulas | Adds up to ten more oblique limbs to the initial three |
| Ruggedness | Raises weathered rock and cliff propensity |
| Beaches | Lowers nearshore slope and favors sand |
| Islets | Attempts up to five extra rocky outcrops |

These are tendencies. Overlap, erosion of thin spurs, available space and rejection affect the counts. Inputs have continuous weights with rounding for discrete counts.

## Domain and geometry

Use [World.derive](SEED_ARCHITECTURE.md). Negative shape indices −1 through −7 set independent defaults. Coastline index −1 chooses 4.70–5.30 million m² as an interior target. Shape, coastline and rocks use the attempt number separately. Elevation and geology use index 0. Future vegetation draws cannot perturb the shape RNG. The random 128-bit directory suffix is independent of terrain. Reproducibility is tested on this engine and architecture. Changes to noise, random distributions, graph interpretation, acceptance or geography require version review.

A 192² scratch signed field combines seven positive, overlapping ellipses placed along a rotated quadratic curve with jitter, taper and bend. Limb anchors sample the spine with replacement, so limbs can cluster on one end. Independently tilted cuts recess the coast. The code takes maxima of positive fields and minima with inverted cuts. These are approximate implicit distances. It rejects clipped scratch silhouettes. Center the dry extent and scale both axes by the square root of target area divided by dry sample count. This preserves aspect ratio and does not stretch the result to fill the square. See [coast shaping](COASTLINE_GENERATION.md) and [acceptance](ISLAND_VALIDATION.md).

## From plan to terrain

The center is (0,0) in XZ. North is −Z and Y=0 is sea level. The bounds are [−2048,2048) in X and Z, [−96,224) in Y, in meters. The [production transform](WORLD_COORDINATES.md) remains 0.5 m per finest sample. The native graph uses absolute sample coordinates, bilinear float images at (x/16+256,z/16+256) and vertical signed distance y−2h in native units. Exterior water covers the repeat seam. Identical world coordinates address the same input across LODs. Steep slopes make this a distance approximation.

Unedited heights come from the planning layer. Negative distances extend below the surface. Transvoxel, 16³ data, 32³ mesh, native edits and SQLite changes retain the full volume including underground cavities. No 3D world array or per-sample GDScript worker is used. Islands request 1024 m with six clipbox levels and LOD0 collision. Distant colors favor a surface approximation to avoid exposing deep layers at coarse sampling. The actual stored material remains editable. See [maps](GEOGRAPHICAL_MAPS.md).

Stage 3B can replace the inland portion of `_relief` with independently seeded permanent mountains and geological controls. Retain the shoreline sign contract, rerun harbor, spawn and area validation and assign a new version before publishing new checkpoints. Preserve a compatible reader for old islands or provide explicit migration. No mountain, drainage or settlement system is included here.

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3C

Stage 3C introduced [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.

## Stage 3D

New exploration uses [Salish v4](ISLAND_CHARACTER.md). The previous generators remain available for checkpoint restoration. See [geographical validation](GEOGRAPHICAL_VALIDATION.md).
