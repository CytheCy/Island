# Salish v4 diversity survey

[504 planning records](character/survey.csv) · [50 consecutive charts](character/atlas.jpg) · [Reproduction](GEOGRAPHICAL_VALIDATION.md)

## Sampling

Run one independent v4 plan per key. The 350 default keys span 845301–845650 and include all 140 Stage 3C keys. Hold out 723501–723600 for evaluation after choosing the generation settings. Another 54 distinct keys 650100–650153 exercise six configurations nine times each. Their remainder modulo six selects all minimum, all maximum, alternating minimum and maximum, fully wet, high mountains with broad agricultural valleys and shelter, or fully dry. Fully wet and dry override moisture, streams, retention, wetlands, ponds and lakes. All unspecified controls remain automatic. These stress cases are excluded from default percentages.

An interrupted held-out batch resumed at the next unwritten seed in each half. The analysis checks the number of unique keys and the row count. There are no substitute keys. Charts, plan heights and other regional arrays were written before the offline analysis. No playable worlds were instantiated in this survey.

## Validity and opportunities

| Measure | Matched 140 | All 350 default | Held-out 100 | Extreme 54 |
|---|---:|---:|---:|---:|
| Valid plans | 140 | 350 | 100 | 54 |
| Hectare lake | 18 | 37 | 10 | 16 |
| Retained basin | 127 | 325 | 91 | 27 |
| Flowing watercourse | 88 | 223 | 59 | 25 |
| Wetland outside basin | 118 | 302 | 82 | 35 |
| Mean wetland % | 2.761 | 2.484 | 2.556 | 10.305 |
| Mean freshwater m² | 8,531 | 8,514 | 8,380 | 12,486 |
| Single coastal hectare | 61 | 159 | 52 | 26 |
| Connected waterfront terraces | 121 | 300 | 86 | 28 |
| Hectare farm screen | 125 | 323 | 90 | 35 |
| Regional summit ascent | 140 | 349 | 99 | 49 |

The first column is a subset of the second. Across all 504 plans, land ranged from 4.571 to 5.416 km², main component share was at least 97.0026%, and minimum reported margin was 100 m. Every plan had a screened landing. No invalid drainage or conservation failures were recorded. All 90,736 inland wet center probes had positive water and none rose more than 25 mm downstream. These exclude the final sea step, sub-grid distances between probes, visible edge shape and changes after editing.

Stage 3C had no hectare lake, 81 flowing islands, 128 retained, 102 wetland, 37 coastal hectares and 124 farm hectares on its 140 keys. V4 changed the coast on those keys. The 61 coastal hectares in v4 use the same footprint test. The 121 connected opportunities use a separate, more permissive [terrace test](PLACEMENT_SUITABILITY.md). They cannot be interpreted as 121 intact hectares.

Across the 450 random defaults, 47 (10.4%) had a lake and 386 (85.8%) had a waterfront opportunity. The latter exceeds the exploratory 70% goal but deserves caution. A connected strip of potential land may be narrow and the approach has not been tested by a vessel. There were 31 completely dry plans and 115 with a four-connected wetland patch of at least a hectare outside mapped freshwater. Mean wetness coverage of 2.50% hides a median of 0.232%. The very wet tail includes 845528 at 42.8%, which may be excessive. Seed 845306 has 1.20 km² in one connected marsh screen. This is saturation potential, not standing water.

Mean channel length including seasonal beds rose to 1,532 m, with 236 islands gaining a tributary and 103 having at least one potential cascade step. Narrow parallel headwaters still occur. Local catchments remain fragmented. The 350 defaults average 813 closed sinks compared with 935 in the older survey. The temporary erosion filter, changed relief and changed seeds all affect that comparison.

Summit approach searches failed on 845626 and 723520 among defaults. The separate primary-harbor tree could not reach the exact summit on 68 of 450. One reached it at road tier, 130 at walking tier, 247 at hiking tier and four only through possible crossings. This is independent of an ascent beginning on low ground elsewhere. The road screen reached a mean 13.1% of principal land. The full tree averaged 92.8% with a minimum of 7.46%.

## Repetition and parameter response

Normalize the land mask by centroid and area to approximately 1,600 occupied samples on a 96² lattice. Align its principal covariance axis and choose the better overlap of the two possible signs. Across 126,756 distinct pairs the mean intersection over union was 0.5215. The closest pair, 845397 and 845479, reached 0.7888. Their summits are 86.8 and 122.3 m, with a hectare lake on the former. No exact repeat appeared. A near-circular island has an unstable principal direction. The metric loses small features and does not test arbitrary rotations, reflection, scenery or what the walker sees. The Stage 3A mean was 0.519 with different sampling. These values give no evidence of a major change in average silhouette overlap.

| Descriptor across 450 automatic keys | Range | Mean |
|---|---:|---:|
| Principal-axis aspect | 1.000–1.928 | 1.217 |
| Half-turn asymmetry | 0.133–0.701 | 0.357 |
| Grid compactness | 0.040–0.296 | 0.111 |
| Bay observations | 6–25 | 12.89 |
| Separated narrow lobes | 0–13 | 5.34 |
| Summit setback m | 155–882 | 405 |
| Mean land height m | 16.1–45.5 | 27.5 |
| Principal land below 8° | 14.6–64.2% | 36.2% |
| Principal land above 35° | 0.08–21.79% | 5.35% |
| Ridge influence above 70/255 | 3.84–33.03% | 17.26% |
| Valley influence above 96/255 | 0.008–17.87% | 6.63% |
| Within-island hardness standard deviation | 0.092–0.385 | 0.246 |
| Usable ground ha after neighborhood check | 3.76–270.41 | 109.48 |

Asymmetry is one minus the share of occupied samples agreeing after a half-turn. Compactness uses 4π times area divided by squared grid perimeter. Grid edges overcount diagonal coasts. For lobe counts, exclude ground within 144 m of the inland core at least 128 m from shore, then count remaining connected areas above 6,400 m². Some lobes are the ends of broad islands. The largest remaining patch is a peninsula proxy. Bay spacing and shelter come from the [coastal scan](COASTLINE_GENERATION.md).

Pearson associations between automatic inputs and outcomes were +1.00 for height and summit, −0.75 for placement and setback, +0.60 for ridge prevalence and ridge area, +0.42 for valley width and valley area, +0.98 for moisture and mean soil moisture, and +0.95 for regional contrast and hardness variation. Coastal complexity versus perimeter was +0.32, bays versus observed bays +0.30 and elongation versus aspect only +0.20. Controls share character biases. These associations do not isolate causal effects. On fixed seed 158, changing height from 40 to 50 to 60% produced 126.8, 139.0 and 151.2 m. The peak shifted by 16 m once. Integer feature counts, changes in the accepted attempt and the lake eligibility threshold can give discontinuous results. Ten of 350 defaults reached full shape relaxation.

The [atlas](character/atlas.jpg) shows a recurring curved or lobed body with branches at its ends, and a persistent preference for a single main mass of high ground. Compare the compact 845322 with the hooked channel of 845306 and the highly divided shore of 845318. The strongest text labels were Marshland (102) and Dry coast (95) while Woodland led only twice. These are relative descriptions of traits, not classifications of vegetation. Neither appearance nor play experience follows directly from a score.

## Reproduce interesting islands

Use Generate with the seed, blank domain overrides and Auto sliders. Example JSON files can also be imported from Recipes.

| Seed | Reason to inspect |
|---|---|
| [845571](character/salish-845571.json) | Largest surveyed default lake, 4.4544 ha at 8 m resolution |
| [845530](character/salish-845530.json) | 25 bay observations and 17 qualifying terrace screens |
| [845643](character/salish-845643.json) | High summit, rolling lowlands and a large connected landing screen |
| [845395](character/salish-845395.json) | Lobes, satellites and 12 components |
| [845377](character/salish-845377.json) | Long, rugged taper and small ponds |
| [845310](character/salish-845310.json) | A deeply cut dry island |
| [845339](character/salish-845339.json) | Steep, rocky lake country |
| [845301](character/salish-845301.json) | Very damp ground and a screened landing just short of the terrace threshold |
| [845322](character/salish-845322.json) | Compact pastoral end of the shape distribution |

Try world 158 with only the geology or water key set to −887, 433 or 1407. Compare [geology](character/geo-pairs.jpg) and [water](character/water-pairs.jpg). The [lake](character/water.jpg), [wetland](character/contrast.jpg), [mountain](character/relief.jpg), [coast](character/coast.jpg), [peninsula](character/peninsulas.jpg) and [waterfront](character/waterfront.jpg) sheets compare high and low examples. [Marked landings](character/landings.jpg) shows where candidate terraces are located.
