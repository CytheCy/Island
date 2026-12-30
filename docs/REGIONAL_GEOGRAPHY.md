# Regional geography queries

A completed v4 plan exposes the existing [geological](GEOLOGICAL_QUERIES.md) and [water](HYDROLOGICAL_QUERIES.md) values through `plan.query(Vector2(x,z))`. Units are meters east and south. Outside the half-open 4,096 m square returns an empty dictionary. Query only expanded plans. Packed indices address 8 m samples. Fields describe original geography.

| Key | Meaning |
|---|---|
| regional_hardness | Relative resistance, 0–1. Soft districts favor cover, broad benches and damp pockets |
| agriculture | 0–1 estimate combining ease, low elevation, flood and channel clearance, moisture and soil |
| settlement | 0–1 dry ground estimate with coastal and freshwater exclusions |
| access | 0 disconnected or excluded, 1 road screen, 2 walking, 3 hike, 4 potential crossing |
| region | Legacy address tile. Geographical transitions do not follow tile boundaries |

The geology seed sets the frequency of a two-octave province field between 0.00054 and 0.00116 per meter. Contrast scales this field before byte quantization. The uplift warp and grain have separate frequency draws. Broad variations in resistance modify base relief, fluting, rock exposure and soil. Softer ground between folds is drawn toward a rolling bench in proportion to the agricultural, rural and village controls. Moisture responds to the field, valley shelter and the signed north–south gradient. Slope, clearance and rainfall can override broad tendencies.

Use these fields for initial screening only. Consult [placement suitability](PLACEMENT_SUITABILITY.md) for connected areas and routes. For future placement, invalidate local decisions after editor changes and sample current support and water using the existing terrain queries. No ecological, transport or settlement simulation runs.
