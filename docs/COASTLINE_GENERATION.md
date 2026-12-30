# From bays to local shore

The scratch field defines large coves, headlands and irregular connections. Bilinear sampling in the final frame adds OpenSimplex-style FastNoiseLite perturbation near the zero contour. Base frequency is 0.0029 per meter, four octaves with gain 0.47. Displacement amplitude ranges from 44 to 162 m and is capped at 3.6 scratch units. This avoids creating dry islands in the constant exterior. Outcrops use a seeded offshore offset, radii around 16–64 m, aspect variation and noise. Some merge into the main shoreline. Cleanup removes tiny spurs and specks. Independent branches and cuts give more direct control of sheltered shapes than repeating a radial perturbation around a central peak.

The coastal grade is a smooth combination of low-frequency geology noise, the ruggedness and beach settings and a weak open-water exposure term. A local slope from roughly 0.105 to 1.275 maps signed coastal distance through a saturating tanh profile. This yields broader shelves on gentle coasts and short steep faces on exposed rock. Farther offshore a smooth depth term varies from 60–470 m out. The plan rounds local ridges while preserving dry and wet signs. Inland, independent noise blends rolling relief and the geological field from 24–340 m inland. Strong grades favor weathered rock, intermediate grades gravel, the gentlest beaches sand. Soil layers and deeper stone retain production registry IDs. These are provisional slopes and material heuristics.

## Potential harbors

* Flood the exterior through water deeper than 2.5 m with more than 20 m of estimated coast clearance. This gives a conservative access proxy at planning resolution. Candidate centers must be at least 44 m from land with at least 4 m depth. No bathymetric navigation guarantee follows from this test.
* Start on principal land 20–36 m inland, at least 2 m high. Estimate outward direction from distance differences. Check the water 104 m out, an intermediate wet point at 56 m and inland clearance 48 m back. Count land interception in 16 bearings sampled at 160 and 320 m. Require at least nine such bearings. Bays count separated qualifying observations at 360 m spacing, before the stricter landing test. This is a proxy, not a count of named hydrological features.
* Filter by grade and the elevation of four neighboring samples. Rank by shelter fraction minus 0.24 times grade. Keep sites at least 300 m apart, retaining water center, approximate radius, depth, sheltered bearings, score and landing. The different spacing means one bay can have multiple landings.
* The initial walker faces the selected water point after local mesh readiness, six quiet frames, a floor ray, capsule clearance and occupancy checks. Unsafe new starts trigger a local search up to 24 m. If it fails the player can retry or accept an alternate shore. Home recovers to the first shore. F6 cycles shore sites and the inland high point. Valid checkpoint poses take precedence over suggested starts.

Shorelines still exhibit polygonal edges, especially where small features are sampled at the coarsest 16 m spacing. The current grade and distance fields provide future rock, sediment and erosion inputs. No sculpted erosion, water physics or harbor construction occurs.

## Stage 3B

New generated islands use [Salish v2](GEOLOGICAL_GENERATION.md). See [query units and sampling](GEOLOGICAL_QUERIES.md) and [measured costs](STAGE_03B_BENCHMARKS.md). Stage 3A data and acceptance remain available through the version 1 path.

## Stage 3D

See [Salish v4 geometry](ISLAND_CHARACTER.md) for the new spine, irregularity and shelter controls and [placement](PLACEMENT_SUITABILITY.md) for the connected waterfront screen.
