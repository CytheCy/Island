# Art Style Lab

Use the pinned Godot 4.8 and Voxel Tools install described in the [README](../README.md). Run `./art.sh` and choose **Generate New Island** or **Saved Islands**. Use the usual map, landing, advanced controls and recipes. New visits default to [Salish](SALISH_VISUAL_STYLE.md). The dedicated launcher honors its own last comparison. Ordinary `./run.sh` visits honor **Settings → Island style**. Press **F8** to tune the current style or Ctrl with a style number to begin comparing. The lab stays out of Cedar Cove, Stage 2A and the synthetic test.

| While exploring | Action |
|---|---|
| Ctrl + 0, 1, 2, 3, 4, 5 | Original Stage 3D, Natural Pacific Northwest, Cozy Storybook, Detailed Voxel, Painterly Hybrid, Salish |
| M | Switch between the common Stage 3D lighting and the complete treatment |
| H | Hide or restore the comparison and gameplay overlays, including F3 |
| F8 | Open or close live tuning. Escape also closes the panel |
| [ and ] | Previous and next fixed camera on this plan |
| R or Escape in a reference view | Check collision at the held player pose and resume walking |
| F3, F4, F5, F6, F7, F9, Home | Existing production controls while walking |

Choose a style first. Each style shortcut loads its defaults. To keep slider changes use [Save](VISUAL_PRESETS.md) before switching. The panel pauses walking. Sliders still update rendering. In materials-only mode the sky, shadows, ambient light, sun and fog stay fixed, so the corresponding sliders take effect when returning to full lighting. The original baseline is read-only.

Start on 158. Look along the waterline, then turn inland and walk uphill. Compare the same hillside using M. Try the cliff on 845305, wet ground on 845306 and the lake on 845571. See the [camera list and galleries](VISUAL_COMPARISON.md). Bracket views hold the player in place, disable brushes and move the streamer. Allow time for each view to settle. Leave F7 overhead before using brackets. Changing **style** leaves the viewing request, camera, edits and geometry in place.

To expose a section during play, walk to dry high ground. Press F4 and point down a few metres ahead. Scroll to a 3 m radius, click to dig, wait for collision and repeat lower in the cut. Use Z to undo. The Excavation reference camera looks at an unmodified site unless it has already been dug. The gallery runner excavates only in its own temporary world. F5 still explicitly writes a terrain checkpoint. Visual presets are independent of F5.

## Salish controls

Scroll down past Quality to tune the [palette](SALISH_PALETTE.md) and [eastern skyline](DISTANT_MAINLAND.md). With Salish selected, try the beach at 158 and look east. Toggle **M** to compare turf under the original daylight. Return to full lighting to see the skyline. Set Mainland visibility to 0 to remove both layers. Reset style restores the factory direction, colors and detail levels. Custom presets are manual loads. See the [4A.1 views](STAGE_04A1_VISUAL_COMPARISON.md).

## Stage 4B

**Ground Materials** in F8 displays adjacent samples on a flat area, incline and vertical cut. With the panel closed, use **1–4** for a closer look, **I** to reframe, **[ ]** to change sets and **R** to walk. During a walk **I** reports the nearest solid under the center ray. **B** switches only the Salish ground. See [inspection and data sources](GROUND_MATERIALS.md).

## Stage 4B.1

[Ground Details](DECORATION_QUALITY.md) follows Geology in the scrolling controls. G toggles physical details after closing F8. B continues to compare ground shaders. Choose a family in the object gallery to compare three enlarged forms, then use the bracket keys to browse or R to return. Selecting a Ground Materials set instead shows grouped objects at their nominal sizes. These temporary controls stay separate from named style presets.

## Stage 4C

[Geology](ROCK_FORMATIONS.md) starts the scrolling controls. Inspect all ten variants of a family or set Variant to 0–9. Use Palette, Geometry, Shadows and the four finish controls to study [stone shading](ROCK_MATERIALS.md). On v5, inspect independent rocks, supports, hulls and detail levels at a fixed view. Density and Distance adjust visibility only. Return Density to 1, Distance to 36 and Independent rocks to on before walking so all obstacles are visible. The older ground switch G remains separate. These controls reset on leaving the visit.
