# Material presentation

The [production registry](../production/materials.gd) and [geological layer rules](GEOLOGICAL_MATERIALS.md) are authoritative. The renderer reads Transvoxel's four packed IDs and weights per vertex. It interpolates both the tinted result and the fractions assigned to grass, stone and coastal material. The switch happens after generation. The lab does not write SDF, channels, suppression bits, browser inputs or manifests.

| Input | Visual treatment |
|---|---|
| 0 | Air, no surface |
| 1 | Meadow base, sun-facing straw and darker moist turf. On steep walls grass gives way to earth |
| 2 | Dark humus under turf |
| 3 | Lighter ochre subsoil |
| 4 | Redder clay |
| 5 | Pale sand with a darker tideline |
| 6 | Muted gravel, stone inclusions in Detailed Voxel |
| 7 | Weathered grey, cooler high up |
| 8 | Denser slate |
| 9 | Charcoal basement |
| Visual swatches 10–12 | Dry grass, moist ground and stream sediment, never stored as IDs |

The grade texture and wetland/sediment pair come from the existing ground material. A 512² R8 moisture map adds 256 KiB for v3 and v4. V1 and v2 use neutral moisture and zero wetland influence. Ocean shading samples a 512² float height map of the original shelf. It can disagree with cuts, fine shores and distant simplified ground. The maps use the same centred UV transform and bilinear filtering across block boundaries. No per-pixel calls to planning or terrain queries occur.

Local tint follows the actual mix. The top of a bank blends toward the sediment swatch. Colour on a vertical cut retains the physical soil and rock layers. At 32–112 m, local tint blends into a grade and altitude estimate to avoid importing buried layers onto distant surfaces. Distant paints and deep cuts therefore lose some specificity. The full registry is available for painting in the existing development tools. Normal shallow cuts rarely reach basement at −91 m. The [excavation plate](art/excavation.jpg) shows naturally encountered layers.

For a new treatment add a name and corresponding LAND, AIR and LIGHT rows in [styles.gd](../art/styles.gd). Use the existing indices and sRGB swatches. Reuse the shared shading path for palette changes. For a new shading technique branch on the style number in the shared shader. Update the validated preset version/ranges, chooser binding, gallery labels and tests together. Keep future object palettes separate from physical material IDs.

## Stage 4A.1

[Salish](SALISH_VISUAL_STYLE.md) preserves the registry and the regional maps above. See the [swatches and controls](SALISH_PALETTE.md) and [excavation comparison](salish/full-underfoot.jpg). A local sea-level perimeter test gates the ocean plane on enclosed inland cuts. It reads live SDF and leaves water queries and saved data untouched.

## Stage 4B

[Ground materials](GROUND_MATERIALS.md) now implement the production Salish surface. The existing registry and reference presentation remain available.
