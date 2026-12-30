# Salish palette

These are display-space starting colors from [Styles](../art/styles.gd). The rendered values change with light, grade, weathering, distance and the mix of material IDs. The last three land swatches are visual modifiers.

| ID or role | Hex | Use |
|---|---|---|
| 0 | 000000 | Air, no surface |
| 1 | 7e924c | Meadow and olive turf |
| 2 | 684831 | Dark topsoil beneath turf |
| 3 | 92633f | Ochre subsoil |
| 4 | a45e44 | Clay |
| 5 | bfaa88 | Warm gray sand |
| 6 | 948779 | Gravel |
| 7 | 83888b | Weathered stone |
| 8 | 57616d | Blue slate |
| 9 | 373e48 | Charcoal bedrock |
| Dry grass | c2a35f | Straw and golden olive in dry, exposed places |
| Moist ground | 456b3f | Sheltered moss and fern greens |
| Sediment | 987853 | Stream deposits on upward-facing banks |

| Environment | Hex | Behavior |
|---|---|---|
| Offshore and shallows | 194964, 458e89 | Deep blue, muted green over the shelf |
| Freshwater | 235875, 468c82 | Cool pond center, greener edges and flowing water |
| Sky and horizon | 3475af, e3eae7 | Blue above, luminous neutral horizon |
| Haze and ambient | acc9d9, b8cfe5 | Cool distance and shadow fill |
| Sun | ffe1bb | Mild warmth, energy 0.43 |
| Mainland | 82949c to 51779e | Slate tint mixed into the local sky, midpoint by default |

## F8 adjustments

* **Natural color** varies the response to regional changes in humidity and pigment. **Dry grass** changes the amount of straw, **Grass saturation** alters its color strength. **Painterly variation** controls the soft field and **Geometric detail** sets the chip amplitude. Detail scale defaults to 12.5 cm.
* **Rock warmth** shifts exposed stone between blue and mineral gray. **Soil contrast** adjusts earth around a middle value. **Sand warmth** adjusts the balance of tan and cooler deposits. Sparse light marks can read as shell or mineral fragments. These share the existing ground shader.
* **Ocean depth color** shifts the offshore swatch. The shared **Water color** control sets saturation. The existing depth and flow inputs still determine freshwater colors. Salish reduces the ocean crest highlight to 48% of the Stage 4A styled contribution.
* **Sun warmth**, **Ambient light**, **Shadow intensity**, **Fog density** and **Haze warmth** affect full lighting. The defaults use 0.79 ambient energy, 0.62 shadow opacity, 1.5 requested shadow blur and 0.00078 fog density. The graphics quality setting still controls dynamic shadow availability.

The strongest warmth belongs in sunlit grass and earth. Preserve the distinction between pale dry sand, wet dark sand, soil and straw. Use [matched views](STAGE_04A1_VISUAL_COMPARISON.md) to check the balance. Regional beach classes, authored shell shapes and finer ground layers remain future material work.

## Stage 4B

The original palette remains the starting point for [grass](GRASS_MATERIALS.md), [earth](SOIL_MATERIALS.md) and [beaches](BEACH_MATERIALS.md). Secondary pigments are defined in [Surfaces](../art/ground/surfaces.gd).
