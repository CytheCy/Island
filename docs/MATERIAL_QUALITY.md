# Material quality and tuning

Settings → Quality sets the upper bound. The Art Style Lab Quality slider can lower that bound for Salish 4B. The effective value is the smaller integer. The reference shader retains the original independent art quality so its default remains reproducible.

| Graphics option | Ground |
|---|---|
| Low · 0 | Regional and landscape washes, physical contacts, simplified close marks and shoreline shingle. Skips local pigment, secondary grain and normal detail |
| Medium · 1 | Adds local breakup, fine/coarse mineral mixing, restrained surface response and changing roughness |
| High · 2 | Adds a finer, rotated frequency of both the close and mineral masks |

Use **F8** to adjust the following controls. Choose **Reset style** to restore factory values and the production ground. Save a named preset first to retain manual adjustments. **B** compares ground shaders only, under the current daylight. The mesh request and shadow ranges stay fixed during that comparison.

| Control | Effect |
|---|---|
| Regional variation, Local variation, Painterly variation | Color grouping at decreasing scales |
| Natural color, Saturation, Contrast, Brightness | Environmental tint and final color grade |
| Surface detail, Detail scale | Intensity and apparent spacing. At the default 0.125 setting the close tile covers 4 m |
| Geometric detail, Surface relief | Mineral contrast and shallow normal response |
| Moisture influence, Roughness | Dampness response and roughness multiplier |
| Transition width | Width within the mixed-weight interval, in normalized units |
| Grass variation, Dry grass, Grass saturation | Turf character |
| Rock variation, Rock warmth, Soil variation, Soil contrast, Sand warmth | Rock and deposit balance |

The 4A.1 format-1 Salish key set is accepted intact. Four added controls default to 1 except Transition width at 0.65. The existing style 1–4 presets retain their exact schemas. An older reader can reject a new extended Salish preset. The selected lab sample, camera, ground comparison flag and quality ceiling are separate from named presets.

All modes use the original view distance. Mip filtering and camera-space distance reduce fine contrast before the far cover estimate. A normal accent recedes over 5–17 m and marks over 9–32 m. Grazing angles, extreme custom detail scales, steep projection changes and the original instantaneous mesh LOD switches remain worth checking. Compare the [measurements](STAGE_04B_BENCHMARKS.md) before raising default costs.
