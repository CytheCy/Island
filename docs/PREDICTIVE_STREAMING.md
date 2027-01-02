# Predictive streaming experiment

## Decision

Keep one centered viewer for ordinary play. The experiment can improve forward availability in some configurations. A sudden reversal can put the stopping corridor on the side the viewer just stopped requesting. The single-viewer result justifies a separate transportation test with explicit speed limits. It does not justify a global increase in pedestrian work or a second viewer.

## Native demand

[Terrain](../production/terrain.gd) uses six LODs on a 1024 m island view, 32-sample meshes, 16-sample data blocks and collision only at LOD0. The pinned extension's `voxel_lod_terrain_update_clipbox_streaming.cpp` converts the near band to whole chunks and rounds the non-root box outward to even chunk boundaries. The first band of 64 samples means a nominal 32 m at half-metre spacing. The extra span depends on position and direction. A fixed view distance cannot be treated as a collision radius. The viewer's far distance and vertical ratio primarily affect the last level. There is no independent forward cone control.

[Travel fixture](../tests/world/travel.gd) creates separate visits with first bands of 64, 96 or 128 samples and leaves the secondary band, scale, viewer count, precision and far distance unchanged. Each has a centered control and a [velocity-biased pass](../tests/world/prediction.gd). Only the camera rig advances without a safety gate. The native viewer follows the predicted position. The rock stream can track a separate physical subject in this experiment so its 20 m collision ring stays with the subject. The experiment does not write player settings.

The predictor projects scalar speed over the measured transfer delay clamped to 50–800 ms. Acceleration is limited to −6 through +3 m/s². Required reach is the projected stop on the observed grade plus travel during delay and one reaction interval, with 3 m for the footprint and edge. Subtract the configured nominal radius and clamp lead to 0–12 m. Slew at 24 m/s, drop lead immediately on a turn with direction cosine below 0.7, loss of the movement gate or speed below 1 m/s. Above 2,000 native tasks do not grow the lead. The limit preserves at least 20 m nominal trailing demand in the tested configurations. Publication still has to be verified. These thresholds are experimental. The script adds no worker queue, keeps constant predictor state and cannot set a hard cap on native tasks.

## Evidence and interpretation

Run `TRAVEL=1 ./tests/world/contact.sh --headless` and pass the resulting contact log to `python3 tests/world/travel.py`. It prints a table and saves structured observations beside the log. [Numbers and host conditions](STAGE_04C3_BENCHMARKS.md) include the highest speed with no sampled loss in each configuration.

* At seed 158 the seam comparison uses four one-second opposing passes at 60 physics steps/s centered on (1332.75, 416) in XZ. Each stop includes wheel stations every metre and the exact endpoint. Broad downward sweeps centered on the nearest plan height reproduce 4C.2. The prefix is cut at the first unavailable wheel. Keep counts outside the mesh gate separate from in-gate shape misses. The latter can include delayed publication, range and surface effects.
* The cold probe observes first editable data, first passing mesh gate, first wheel hit and ordinary landing release separately. Larger bands can already cover the probe before relocation. Do not mistake a resident result for cold generation latency. Native stage timings cannot be inferred by subtracting two global queue samples.
* The corner route repeatedly ramps speed from 13 toward 22.22 m/s over four 90° turns. It samples a 55 m [clearance corridor](TRAVEL_SAFETY.md) every 15 ticks. Real obstructions can shorten it even with no native backlog. The rig logs braking advice without applying it. A separate test samples a one-cell coastal strip, creek and cliff.
* Headless scripts do substantial synchronous physics work. A nominal 60-step second is not necessarily a real second. Do not extrapolate the one-second runs to a long motorway, curves, traction, weather or loaded vehicles. Retest before promotion, including grade, obstacles beyond active rock range, steering, braking during frame stalls and stale collider invalidation.
