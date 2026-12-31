# Why Salish v5 changes the field

The [control plates](STAGE_04C_VISUAL_COMPARISON.md) isolate ground objects. On seed 845305 the headland at (1512, 29.261, −1648) has horizontal steps and long dotted incisions even with debris disabled. The more distant upland and the grass and water controls do not all have that defect.

## Differential diagnosis

| Stage | Evidence |
|---|---|
| Planning | The 8 m grade map controls where the defect appears. The v4 macro height and water bed are shared unchanged with v5. The repetitions disappear when only the local field changes. Broad pointed peaks, the 8 m coastal outline and some planar facets remain. |
| Density | In [the old graph](../island/field.gd), a 0.83 m sine term uses 0.62 radians per vertical meter with a slowly drifting horizontal phase. It alternately compresses and expands a steep face roughly every 10.13 m in height. A second line of weakness near Y 13 cuts a much larger recess. |
| Joints | The v4 term subtracts up to 0.54 m wherever the absolute joint sine is below 1/6. Near a zero the nominal half width along X is about 0.64 m before warp, sometimes smaller across the gradient. Different lattice phases sample the trough at different depths. Remeshing cannot reconstruct the missing subvoxel samples. |
| Materials | At LOD0 the v4 probe saw ID 7 first on all 1,081 crossings. Grass or gravel alternation cannot account for the teeth. At long range a grade/elevation approximation replaces physical surface weights, so the distant color edge alone is a poor test of the cut. |
| Extraction | A 35³ native buffer centered at this site gave 4,177 raw triangles and 1,755 optimized triangles at LOD0. The unsimplified render retains the dotted lines. Long narrow triangles and isolated coarse facets are easier to see on simplified slopes. |
| Collision | At 33 half-meter X offsets through the same anchor, the median absolute difference between ray contact and interpolated original columns was about 0.001 mm. The maximum was 10.01 mm or less with either optimization setting. This transect cannot bound errors on overhangs. |
| LOD | Moving the viewer 112 m east with the camera fixed loses narrow cuts and leaves large triangular facets. The live transition test compares the extension's active masks against the recomputed masks on all six levels. It cannot certify every seam. |
| Lighting | Suppressing faceting and micro relief leaves the cuts. Hiding the sun removes most of their visual contrast. Directional light reveals the differences in normals. Neither the normal mix nor the light changes the signed field. |

## Replacement

[Bedrock](../island/bedrock.gd) runs the entire v4 planner, then tags the result 5. The [field builder](../island/field.gd) branches before the existing depth and material outputs. The graph uses continuous native noise with three independent indices from the geological key. A broad 52 m fold bends a 20 m rib and an 8 m grain. Compressing the sampling axis along strike elongates both. These periods are feature scales. No summit elevation drives a repeating phase.

Regional hardness, fold value and cover control the amplitude. The rib rises into a locally capped asymmetric crown. A warped zero crossing cuts a groove with variable width and depth where the formation is resistant. Soil thins on raised masses. A single limited lens cuts across coastal bluffs near 10 m with a dipping center and variable strength. Its quadratic dependence on world Y permits multiple solid crossings. The field is a vertical signed approximation. The cuts remain sensitive to coarse sampling. There is no loose-voxel cleanup pass.

The graph tapers displacement toward sea level. A filtered mask fades it around mapped freshwater and channels, reduces it along the approach and reserves the 5 × 5 neighborhoods around landing samples. This is a local correction. It does not move the planned coastline, river network or summit. Native elevations and actual access can differ from the map.

## Reproduce

Run `./run.sh --headless -s tests/rock_probe.gd -- 845305 845310 158 845306 845643 845571` and `./tests/art.sh diagnose 0 --disable-vsync` after creating benchmarks/rocks. The sharpness counter tests a centered second difference greater than 18 cm along either grid axis, using heights in half-meter sample units. It measures abrupt changes, including legitimate corners. At LODs above zero the threshold scales with sample spacing and the footprint grows. Compare versions **within** each LOD. Use the images to distinguish repeated dots from isolated breaks.
