# Regional survey

[Raw data](geology/survey.csv) pairs 845301–845400 from Stage 3A with the next 20 previously unsurveyed keys, through 845420. Each key has one new and one legacy plan. Means weight islands equally. All cells are 8 × 8 m. All 120 met area, principal share, boundary margin and summit checks. The two plans had identical wet/dry masks and identical heights at every water cell and through 44 m inland. Harbor counts and bay observations matched. All retained water probes were at least 4 m deep. This measures candidate retention, not vessel safety or usable town sites.

| Metric | Min | Mean | Median | Max |
|---|---:|---:|---:|---:|
| Land km² | 4.678 | 5.016 | 5.031 | 5.321 |
| Principal share % | 97.09 | 99.23 | 99.56 | 100 |
| Harbors | 6 | 12.65 | 13 | 22 |
| Maximum Y m | 103.59 | 144.58 | 141.67 | 192.40 |
| Mean Y m | 21.62 | 29.54 | 29.33 | 43.33 |
| Median Y m | 17.97 | 25.29 | 24.78 | 37.65 |
| Below 40 m % | 55.77 | 80.53 | 81.35 | 91.07 |
| At least 80 m % | 0.85 | 4.57 | 4.18 | 10.27 |
| Slope below 8° % | 13.21 | 24.55 | 24.33 | 38.02 |
| Below 20° % | 51.55 | 72.56 | 72.90 | 90.06 |
| Above 35° % | 0.66 | 6.52 | 5.75 | 16.60 |
| Above 49° % | 0 | 0.75 | 0.63 | 2.65 |
| Rock score ≥0.77 % | 0.04 | 7.39 | 6.14 | 23.27 |
| Valley influence >96/255 % | 0.02 | 6.95 | 6.79 | 16.60 |
| Ridge influence >70/255 % | 5.73 | 16.95 | 16.27 | 34.63 |
| Mountain influence >96/255 % | 1.27 | 6.23 | 5.99 | 11.40 |
| Summit inland distance m | 133 | 399 | 397 | 748 |
| Approach samples | 22 | 52.55 | 49 | 131 |
| Usable ha | 19.94 | 61.49 | 61.21 | 153.00 |
| Largest usable patch ha | 1.26 | 18.28 | 15.69 | 73.49 |

The matching v1 mean summit was 91.50 m, mean land elevation 36.87 m, mean fraction below 8° 25.90% and below 20° 82.30%. The new islands concentrate uplift. In the first eight development previews the ground was unusually gentle. Adding distant glacial hills and strengthening fluting reduced that tendency. In the final survey 117 islands met the 8° design band and 45 met the 20° band. The remainder at 20° were gentler. Further steepening risks losing useful lowlands.

## Footprints and access

Use the magnitude of the centered height gradient, then arctangent. The general usable mask requires principal land, slope under 12°, over 40 m inland and cover over 1.2 m. Require the whole 3 × 3 neighborhood to pass before labeling four-connected patches. Count surviving cell area. This conservative filter removes narrow links and patch boundaries. It does not prove access from a landing.

* 118 islands have multiple usable patches ≥1 ha. The mean count is 9.52. Smaller 0.1–1 ha patches average 63 per island and could support isolated residences.
* Of 120, 105 have a 1 ha general-mask farm candidate under 8° and below 45 m. All have at least one orchard candidate below 75 m with cover over 2 m. 93 have a 2 ha village candidate requiring a 5 × 5 neighborhood below 10°. Only 34 have a full 1 ha coastal patch within 120 m. Consider sites extending farther inland before promising coastal settlements.
* The largest contiguous grade envelopes under 14° and 30° on principal land more than 12 m inland average 105 and 413 ha. These indicate potential road and trail connectivity. They ignore turns, grades along the actual alignment, barriers and current edits.
* Every summit had a planned approach. The [visibility proxy](MOUNTAIN_GENERATION.md) found at least one sea sample from 119 summits. Seed 845359 had none. Some peaks favor inland views.

## Outliers

845329 is steepest by area over 35° and 845362 gentlest. 845327 shows little exposed rock. 845400 reaches 23%. Two early troughs fell entirely offshore. Retrying the opposite flank restored some valley influence on every plan, although 845356 retains very little. A 27 × 27 local maximum filter above 72% of summit height counts 1–9 high points, averaging 2.56. 845417 has nine. This statistic is sensitive to rocky detail. The strike spans nearly the full circle. Similar mountain silhouettes, shallow bowls and excessive local relief remain possible. There is no automated realism classifier.

See the [atlas](geology/atlas.jpg), [matching pairs](geology/pairs.jpg) and [test commands](STAGE_03B_BENCHMARKS.md).
