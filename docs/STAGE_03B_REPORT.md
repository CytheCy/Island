# Island · Stage 3B report

Choose **Generate New Island** in `./run.sh`. New visits use Salish v2. The standard screen needs only a seed. **Advanced tendencies** adds separate coastline and geology keys and nine geological controls. **New geology** keeps the coastline. **New coast** keeps the geological inputs. The same inputs can produce a different mountain location when the available land changes. **Random island** resets both domains. See [controls](ISLAND_PREVIEW.md).

## Terrain and evidence

The [regional generator](GEOLOGICAL_GENERATION.md) retains the validated Stage 3A silhouette. A [warped asymmetric mountain](MOUNTAIN_GENERATION.md) with a variable crown and secondary lobe anchors [folds and a valley corridor](VALLEY_GENERATION.md). Broader sheltered floors preserve potential agricultural ground. The native graph adds tilted ledges, joint cuts and a local weak seam that can form overhangs. The [depth model](GEOLOGICAL_MATERIALS.md) uses the existing nine solid IDs. The renderer blends exposure into distant cover. The regional chart adds rock color, summit shading and optional 10 m contours. The optional interactive 3D preview was deferred to keep previews independent of native terrain streaming.

[Queries](GEOLOGICAL_QUERIES.md) separate immutable plan estimates from original and edited LOD0 probes. F6 cycles landings, summit and regional sites. Relocation retains the collision gate, with nearby ray probes when rock makes a proposed floor too steep. The developer gallery uses separate camera and viewer positions.

The [120-pair survey](GEOLOGICAL_DIVERSITY.md) includes the complete earlier seed set and 20 new keys. Mean summit height rose from 91.5 to 144.6 m while mean land elevation fell from 36.9 to 29.5 m. All coast masks, coastal heights through 44 m inland and candidate counts matched. The smallest principal share was 97.09%. Every plan has a slope-filtered approach from below 32 m. 118 have multiple screened patches of at least one hectare. 105 have at least one stricter agricultural candidate. The 20° suitability band remains a soft target. Only 45 islands fall in the suggested range, with the others gentler.

A fixed-step controller run reached all 101, 91 and 57 waypoints for seeds 155, 156 and 157. The first straight sprint stalled on seed 156 at waypoint 53. The repeat used the existing jump action on stalls, with zero, two and one jump requests respectively. These tests establish three approaches under the actual controller. They cannot certify every mapped route or jump-free access.

## Gallery

[25 relief maps](geology/atlas.jpg) · [Six matched pairs](geology/pairs.jpg) · [Survey data](geology/survey.csv)

Each sheet shows a complete island, mountain, summit view, ridge, valley, countryside, lowland, rock, bluff, bay, walking view and excavation. Captions give summit elevation. These are actual Compatibility renders with the top HUD strip cropped. The full overview raises the near plane, extends the ocean and reduces fog. Most gallery views request 2048 m. The walking benchmark uses 1024 m. Full local captures are under `benchmarks/isle-<seed>-<view>.jpg`. The gallery and benchmark commands are in the [measurement record](STAGE_03B_BENCHMARKS.md).

| Seed | Summit | Seed | Summit |
|---|---:|---|---:|
| [155](geology/scene-155.jpg) | 159 m | [159](geology/scene-159.jpg) | 113 m |
| [156](geology/scene-156.jpg) | 202 m | [160](geology/scene-160.jpg) | 126 m |
| [157](geology/scene-157.jpg) | 154 m | [161](geology/scene-161.jpg) | 129 m |
| [158](geology/scene-158.jpg) | 134 m | [162](geology/scene-162.jpg) | 138 m |

The first pass showed a visible interpolation grid on broad slopes and a long horizontal line across rocky cliffs. Cubic midpoints and a dipping seam reduced these effects. Angular water edges, terracing, faint grid shading, coarse material changes and haze remain visible. Two early rock teleports redirected to shore. With the nearby support search the repeat reached all eight rock areas, moving up to 4 m laterally. The final rock and excavation views use 1024 m requests. No seawater simulation is implied.

## Checkpoints and regression coverage

The [save contract](TERRAIN_SAVE_FORMAT.md) dispatches by stored version. Version 1 keeps its original planning and graph path, with no automatic migration. In the restart test, one process built both versions and saved cuts and material changes. A second process restored them through the catalog. The v2 probes included summit, ridge and exposed shoulder. The test checked changed height, solid stone and deep bedrock, verified the original edit sites lost editability after relocation, then compared excavated occupancy and painted IDs remotely and after restart. This exercised newly created v1 fixtures. No personal saves were opened.

The integration route tested obsolete worker cancellation, preview history, floor contact, a changed physics ray, pose restoration and two independently saved geologies sharing one coast. Headless, XWayland and native Wayland integration passed. The original Stage 3A plan tests and both Lab and production suites ran separately. Queue and voxel-pool checks require no work or active voxel bytes at shutdown. Retained allocations can still grow between scene changes.

## Performance and validation

The [uninterrupted 30-minute run](STAGE_03B_BENCHMARKS.md) on the Core Ultra 7 155U and Intel integrated graphics used Compatibility, 1600 × 900, Medium, VSync on, AC and balanced power. It covered 8.42 km on foot and six minutes of elevated streaming. Average FPS was 59.98 versus 60.00 in Stage 3A. P50/P95/P99 changed from 16.69/18.65/19.52 ms to 16.66/18.29/19.25 ms. P95 still missed 16.67 ms and the worst interval reached 42.48 ms. Floor contact was reported on 98.41% of sampled ground frames. The cause of brief airborne intervals remains unclassified. Peak process memory was 378.8 MiB, about 132.7 MiB incremental versus 111.4 MiB previously. The 1 GiB ceiling held.

The matched 100-seed preview median fell from 1.38 s to 1.10 s with six previews over 2 s versus 29 previously. The isolated run had less contention. Coast retries still dominate the tail. Prepared startup rose from 1.02 to 1.74 s. A separate final XWayland edit took 17.34 ms to submit and 58.47 ms to changed collision. Saving took 125 ms and restores took 2.28–2.45 s.

* The geology suite covered independent domains, regeneration with cached coast, extremes, shoreline equality, height continuity, chart correspondence, masks, gradients, soil, material columns, overlapping native buffers and LOD signs. Initial column testing found unreachable clay. The corrected interval and a targeted gravel probe yielded all eight above-basement material IDs and 208 air-to-solid returns.
* Headless and graphical Cedar Cove, settings, all Lab styles and both production processes passed. The first graphical cove smoke run failed its look check and passed unchanged on repeat. A complete repeat of the three fixed-cove renderer benchmarks passed after an interrupted launcher run. These are separate scenes.
* The short island route verified 141 active transition masks and exercised reversals, valley, country, bluff, ridge and summit. The final clay adjustment was followed by repeat material, process restart, XWayland verification, rock and excavation captures and sustained testing. Native Wayland and the other earlier checks were not repeated after that depth-only change.

## Remaining work

The chart is a macro estimate. Screening a connected slope mask does not prove agricultural quality or road, village or harbor access. Rock contacts, thin ledges, distant paint and fine LOD transitions need more camera and collision coverage. No exhaustive floating-fragment or multi-hour leak certification is available. Stage 3C should first examine drainage outlets and closed basins, recheck candidate access against local geology, then budget incremental work against the measured streaming and frame-time tails. No hydrology, vegetation, agriculture, transport or settlement generation was started.
