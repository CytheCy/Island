# Cover, exposure and excavation

The material registry remains unchanged. Estimate potential cover in meters as 3.8 plus up to 3.06 in valleys minus up to 2.9 on steep ground. Combine coastal grade, the exposure control, gradient magnitude, elevation, signed curvature and that potential cover. Taper from the coastal grade between 14 and 82 m inland. Reduce the final cover with increasing exposure to a minimum 0.06 m. These coefficients live in Geology._weather. The exposed-rock slider changes both cover and relief response.

The native graph uses height, exposure and cover images. At grade above 0.58, tilted beds and a second set of joints displace the surface where heights exceed 7 m. Triangular cuts in a dipping band around 13 m recess certain rock faces beneath the cap. No disconnected boulder meshes are placed. Narrow ledges can disappear at lower LOD. The SDF approximates signed vertical separation and can cross repeatedly in the recess. Inspect individual samples for cave-like support.

| ID | Layer and rule |
|---|---|
| 0 | Air at nonnegative SDF |
| 1 | Grass cover to roughly 0.64 m on deep soil |
| 2–4 | Topsoil, subsoil and clay with successive intervals scaled by cover / 3.2, truncated at the rock contact |
| 5–6 | Sand and gravel near sea level selected by coastal grade |
| 7 | Weathered stone below cover, at exposed grade ≥0.77 or on rocky shores |
| 8 | Solid stone from depth 2 + 1.54 × cover in meters |
| 9 | Deep basement at Y ≤ −91 m |

Depth is measured below the local ledge surface before cutting the weaker seam. A layer thinner than 0.5 m can fall between samples. The near shader uses editable material weights. The distant approximation blends from sand and gravel into grass and weathered stone using grade and elevation, which can mask distant changes. Edits preserve packed indices and weights in the existing block checkpoint. Future plants and agriculture should check the current support and disturbance history before relying on any initial soil estimate.

## Stage 3C

New islands use [Salish v3 hydrology](HYDROLOGY.md). See [environmental queries](HYDROLOGICAL_QUERIES.md), [local water behavior](FRESHWATER.md) and [validation](STAGE_03C_REPORT.md). Earlier saved islands keep their stored generator.
