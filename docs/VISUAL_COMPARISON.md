# Stage 4A comparison gallery

These are in-engine Compatibility renders. Read each row left to right from the Stage 3D reference through Natural Pacific Northwest, Cozy Storybook, Detailed Voxel and Painterly Hybrid. Open the sheets at full size for the captions. The two series share the same row order.

| Lighting | Plates |
|---|---|
| Stage 3D lighting, materials only | [1](art/materials-only-1.jpg) · [2](art/materials-only-2.jpg) · [3](art/materials-only-3.jpg) · [4](art/materials-only-4.jpg) · [5](art/materials-only-5.jpg) |
| Complete artistic treatments | [1](art/complete-1.jpg) · [2](art/complete-2.jpg) · [3](art/complete-3.jpg) · [4](art/complete-4.jpg) · [5](art/complete-5.jpg) |
| By location | [Close-up](art/close-up.jpg) · [Coast](art/coast.jpg) · [Inland](art/inland.jpg) · [Mountains and cliffs](art/mountains.jpg) · [Freshwater](art/freshwater.jpg) · [Excavation](art/excavation.jpg) · [Distance](art/distance.jpg) |
| Native display | [Shore, ground and cliff](art/native.jpg) |

## Revisit the sites

Use `./art.sh`, enter the seed with automatic tendencies, start exploration and use the bracket keys. The available views depend on the generated sites. The labels refer to candidates on the original chart. Pond includes lakes. Dry targets a sunny slope with a low moisture score. Wetland indicates suitability, including ground without standing water.

| Seed | Captured sites |
|---|---|
| 158 | Shore, Close, Meadow, Creek, Excavation, Summit, Overview |
| 845305 | Cliff, Rock, Ridge, Valley |
| 845306 | Wetland, Creek, Beach, Close |
| 845571 | Pond, Shore, Excavation, Overview |
| 155 | Valley, Pond, Meadow |
| 845310 | Dry, Cliff |
| 845530 | Harbor, Beach |
| 845643 | Summit, Close |

[View construction](../art/views.gd) uses original plan sites, grade, gradients, original terrain height and deterministic offsets. Shore and Meadow use eye height. The Close camera looks down from 1.68 m. Creek and the landscape views look back up a local gradient. The standard request is 1,024 m with 72° vertical FOV. Only Overview moves the viewer to the centre, requests 2,048 m, sets fog density to 0.00005 and places the camera at (0, 2990, 100) looking at the origin. Both modes use those exact settings across that row. This diagnostic shows the outline. It understates the normal distance haze and does not extend water batch visibility.

The runner holds the camera, waits for streaming to settle and compares all ten combinations before moving. The Excavation series applies three overlapping 3 m digs at depths 0.75, 3.1 and 5 m once in temporary data. Its section is shared across styles. Water ripples remain animated. Exact camera transforms, seed and resolution are printed as POSE records. Compare across columns within a row. The full-screen 16:10 images have a different horizontal crop from the 16:9 runs.

## Files and reproduction

Full-size PNGs live in `benchmarks/art/{full,material,native}-<seed>-<site>-<style>.png` in the local workspace. For example, `benchmarks/art/full-845305-Cliff-3.png` is the Detailed Voxel bluff. The labeled sheets live in `docs/art/`. Motion sources are `benchmarks/art/motion-<style>-<frame>.jpg`. The five individual videos are `benchmarks/art/walk-0.mp4` through `walk-4.mp4`. The combined comparison is `benchmarks/art/comparison.mp4`. The clips replay a small lateral move and yaw at the Close site, 72 frames per style at 24 fps. Frame readback and encoding make these unsuitable for timing.

Run in order with one visible window. Pillow with DejaVu Sans assembles the plates. FFmpeg is used only for the optional videos.

```bash
./tests/art.sh sheets 0
./tests/art.sh native 0 --fullscreen --resolution 2880x1800
python3 tests/art_gallery.py
./tests/art.sh motion 0
./tests/art_motion.sh
```

To repeat an individual row use `ART_VIEWS=Creek ./tests/art.sh sheets 158`. For the interactive comparison use [Art Style Lab](ART_STYLE_LAB.md). The [report](STAGE_04A_REPORT.md) covers visible limitations.

## Stage 4A.1

The [new gallery](STAGE_04A1_VISUAL_COMPARISON.md) repeats these cameras and adds Salish and compass sweeps. This page remains the original Stage 4A record.
