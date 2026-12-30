# Baking ground masks

The four PNGs under [art/ground](../art/ground/) are original linear data, ready to use offline. The game needs only the existing Godot and Voxel Tools installation. Regeneration is optional. From the repository root run

```bash
python3 tests/generate_ground.py
sha256sum art/ground/*.png
```

The [baker](../tests/generate_ground.py) uses Python 3, NumPy, SciPy and Pillow. This run used NumPy 2.5.5, SciPy 1.18.0 and Pillow 12.3.0. Both random generators use seed 4913. Regenerate the entire set in order. PNG compression and numerical library versions can affect exact bytes. Restart the game after a bake.

| File | Dimensions | R | G | B | A |
|---|---:|---|---|---|---|
| wash.png | 512² | Field 1 | Field 2 | Field 3 | Field 4 |
| marks.png | 1024² | Clustered turf strokes | Clods, cracks and grit | Sand and intermittent ripples | Shell fragments |
| shingle.png | 1024² | Stone value, rim and shadow | Mineral warmth | X slope | Z slope |
| duff.png | 1024² | Needles | Broken leaves | Bark and fine root network | Moss grain |

Cubic fields use wrapped grids. Polygon strokes and mineral silhouettes wrap across all touched edges. Periodic nearest-site distances yield partial cracks and root traces. Two integer wave counts and smoothly varying phase bend ripples across the sand tile. Gravel uses three overlapping stone sizes. The slope channels derive from centered differences of a softened height field. The default 4 m close tile has 3.9 mm texels. A 21-pixel tuft spans about 8 cm. Pebble diameters can approach 21 cm. These measurements describe appearance only.

[Surfaces.mask](../art/ground/surfaces.gd) reads the data without an sRGB conversion, validates dimensions, generates mip chains at visit preparation and binds shared textures. Raw PNG loading works before editor import. The resource path also supports imported texture data when available. Keep alpha as data and prefer lossless settings. A missing or invalid required mask selects the intact Salish reference and emits a warning. For exports include all four PNGs and test the exported build separately.

The approximate mip payload is 17.33 MiB. Region RGBA8 adds 1 MiB, live R8 water support adds 4 MiB for v3–4 and the expanded swatch table adds 320 bytes. CPU copies, allocation alignment, temporary decode buffers and driver caches are additional. No tile cache grows with distance. The data buffers are per visit. No synchronous tile generation occurs during movement.
