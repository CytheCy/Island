# Survey of 100 consecutive seeds

Seeds 845301–845400 were first evaluated after setting the generation rules. All 100 generated successfully. There were 727 rejected proposals across 827 attempts, a proposal rejection rate of 87.9%. Sixteen passed on their first attempt. Later retries can moderate extreme requests. The [data table](islands/survey.csv) contains one row per island. All lengths are meters unless marked.

| Measure | Min | Mean | Median | Max |
|---|---:|---:|---:|---:|
| Land, km² | 4.679 | 5.010 | 5.024 | 5.321 |
| Principal, km² | 4.545 | 4.970 | 4.996 | 5.318 |
| Satellite, km² | 0 | 0.040 | 0.023 | 0.155 |
| Width | 2520 | 3339 | 3384 | 3840 |
| Length | 2600 | 3334 | 3364 | 3864 |
| Principal-axis extent ratio | 1.005 | 1.201 | 1.156 | 1.832 |
| Grid coastline, km | 15.760 | 24.641 | 24.816 | 32.512 |
| Boundary clearance | 108 | 272 | 288 | 508 |
| Components | 1 | 4.25 | 4 | 11 |
| Bay observations | 6 | 12.86 | 13 | 21 |
| Harbor candidates | 6 | 12.64 | 12 | 22 |
| Retries | 0 | 7.27 | 6 | 21 |
| Plan, ms | 615 | 1536 | 1311 | 3893 |
| Chart, ms | 54 | 72 | 67 | 127 |
| Combined, ms | 677 | 1608 | 1380 | 3966 |

The least principal share was 97.086%. The largest discrepancy between the 8 m area and a 2 m bilinear reference was 0.002184 km². Seventy-one previews were under 2 s. P95 was 3.36 s. This batch ran alongside some graphics checks and included changes in power source. Timings exclude survey validation, writing images, UI upload and world loading. Packed planning payload is 3.5 MiB plus 0.75 MiB of chart data per island.

## Shape comparison

Center each land mask at its centroid, scale to approximately 2,000 occupied pixels on a 112² grid and align by the principal covariance axis. Compare each pair by intersection over union, choosing the better of the two 180° axis signs. Of 4,950 pairs the closest were 845312 and 845304 at 0.739. Mean overlap was 0.519. No exact duplicate appeared. Near-round shapes can have unstable axes and small detail can disappear on resampling. This test would miss some visually similar coastlines.

The first 25 seeds appear below in order. Compare the sheltered arc of 845303, the compact triangular mass of 845306, the offset lobes of 845309 and the long inlet on 845325. There is still a bias toward lobed islands and relatively modest overall aspect ratios. The area, margin and robust core requirements limit extreme elongation.

![Twenty-five generated island charts with seeds, areas and dimensions](islands/atlas.jpg)
