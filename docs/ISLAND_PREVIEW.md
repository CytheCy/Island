# Charting and visiting an island

Run `./install-lab.sh` once if the verified extension is absent. Start `./run.sh` and choose **Generate New Island**. The initial chart uses a random key. Enter a signed integer and press Generate, or use Random island. Edit the island name before entering.

![Chart and controls](islands/preview.jpg)

Gold marks the selected starting region. Click near a white marker to select its sheltered landing. North is up. Zoom with the wheel and pan with right drag. The scale follows zoom. The map edge is the generation boundary. The chart shows elevation shading, sand and stone tendencies and a depth ramp. Use the selector to inspect distance, exposure, principal versus satellite components or planning tiles. In these modes each landing connects to its candidate water center.

Advanced tendencies range from Auto at the left stop through 0–100%. Reset restores seeded defaults. Press Generate to apply changes. Start exploration always uses the displayed chart, even if the input fields have changed since generation. Previous and Next retain eight accepted previews including their selected starts and names. Generating from an older preview replaces forward history.

One worker builds a plan and chart. Replacing a request marks it cancelled and keeps only the newest pending request. Checks occur between passes. Leaving joins the worker, which may briefly wait for a pass to finish. Diagnostic recoloring of a finished chart is synchronous. No voxel terrain is constructed for previews.

## Exploring and saving

* Walk with WASD, look with the mouse, sprint with Shift and jump with Space. Escape pauses. F3 toggles diagnostics. Home returns to shore, F6 travels between landings and the high point, and F7 toggles overhead.
* F4 enables the [existing brushes](PRODUCTION_TERRAIN.md). Tab selects dig, add, paint, level or smooth. Click left to apply, right to add. Scroll changes radius. Use 1–9 for material and Z/Y for undo and redo.
* Press **F5** while walking and wait for confirmation. **F9** asks before discarding the session and restoring the last save. Escape → Main menu also warns before leaving. Closing the application directly does not save. Two new visits from the same seed get distinct save IDs.
* Choose **Saved Islands** from the main menu to see name, seed, UTC save time and a thumbnail. Select Load to rebuild and verify the saved configuration before restoring the working database. Thumbnails show the original chart. Changed terrain remains in the checkpoint.

![Two independent saves with the same seed](islands/saves.jpg)

## Stage 3B changes

The main seed drives both domains until overridden. Blank domain fields follow it. **Random island** clears overrides and sliders. **Advanced tendencies** exposes two seed fields and independent **New coast** and **New geology** actions. Retain the world seed and both entries for reproduction. The first ruggedness control belongs to the coast. The second changes inland relief. Sliders keep their existing Auto and 10% steps. The summary includes summit elevation. The last map mode darkens crossings of 10 m contours. The chart stays two dimensional. F6 adds the summit and available named geological sites after the landings. Teleports still require actual floor contact and capsule clearance. A steep proposed destination can shift to nearby support or another site.

## Stage 3C

New islands use [Salish v3](HYDROLOGY.md). Advanced tendencies groups Coast, Geology and Water in tabs. New water keeps the displayed geological and coast inputs. The chart and contours show blue inland pools, dark flowing channels, brown seasonal beds, gold coastal mouths and green wetlands. Additional modes show watershed colors, direction as hue (east cyan, south violet, west red, north yellow-green), flow area on a log scale and moisture, wetland, flood, sediment and absolute erosion ramps from dark to light. A marker denotes a potential start. Actual floor checks still run on entry. See [water interaction](FRESHWATER.md).

## Stage 3D

For the current browser, see [controls and 3D preview](GENERATION_CONTROLS.md), [locks](GENERATION_LOCKS.md) and [recipes](GENERATION_RECIPES.md). New charts use Salish v4.
