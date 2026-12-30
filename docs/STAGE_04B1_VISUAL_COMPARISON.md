# Stage 4B.1 field gallery

Each row uses two Godot framebuffer reads at the same pose. Left is Salish 4B with physical objects hidden. Right shows Medium objects. Both use the existing ground material, lighting, water and mainland. Shader time is held for the paired stills. The lab bench and enlarged library use a dedicated inspection camera. They demonstrate possible groupings and relative shape, without assigning a forest.

| View | Subject |
|---|---|
| [Sand](details/sand.jpg) | Fine sand and near-shore variation across 158, 845530, 157 and 160 |
| [Stones](details/stones.jpg) | Pebble and mixed-gravel beaches at standing height |
| [Shore finds](details/coast.jpg) | Low views toward actual generated shells and driftwood |
| [At ground level](details/angles.jpg) | Beach stone, summit fragment, meadow twig and creek bank |
| [Landings](details/shore.jpg) | First-person view toward water and a wider beach |
| [Meadow](details/grass.jpg) | Open grass, close turf and dry hillside |
| [Rock](details/rock.jpg) | Rocky slope and mountain views |
| [Freshwater](details/water.jpg) | Stream banks, pond and lake edges |
| [Wetland](details/wet.jpg) | Wet ground and broad countryside |
| [Excavation](details/cuts.jpg) | Two island cuts and edited sand and creek banks |
| [Grouped studies](details/bench.jpg) | Woodland floor, shingle, stream and meadow prototypes |
| [Distance](details/distance.jpg) | Valley, ridge and overview beyond the physical detail ring |
| [Library I](details/library-1.jpg) | Stone families, gravel, clumps, broken and whole shells |
| [Library II](details/library-2.jpg) | Glass, wood, litter, cone and moss |

## Motion

[Sand walk](details/Sand.mp4) and [meadow walk](details/Close.mp4) each place 144 matched pairs side by side at 24 fps. Each camera moves about 16.8 m, crosses streaming cells and turns. The path samples collision at nominal eye height with a small vertical bob. These scripted camera captures show parallax and distance transitions. Use the [ordinary controller traversal](STAGE_04B1_BENCHMARKS.md) for timing. Player control, terrain generation and water animation do not derive from the clip.

## Reproduction

Run `./tests/details.sh gallery` followed by `./tests/details.sh motion`. Pillow arranges full frames into the sheets. FFmpeg encodes the local movies with labels. Smaller copies at the same resolution accompany the sheets in docs/details/. Full PNGs, individual variations, higher bitrate movies and JPEG motion sequences are under benchmarks/details/. The repository excludes that directory. In raw names, the final 0 or 1 indicates hidden or shown. Sand8 and Sand11 target catalog families 8 and 11. Close and low-angle shots intentionally select nearby objects. They do not estimate encounter frequency.

## Inspection notes

The ten-seed run produced 83 pairs plus 19 enlarged family frames. Its camera log contains all 53 unique archived 4B pose records. The additional 157 and 160 sites sample other coastal mixtures. Nineteen pairs have zero mean absolute change to four decimal places, including the overview and several distant cameras. Quiet turf can also have no object under the lens. The unchanged views are retained as controls.

The shell ridge on 158 is clearest at a low angle. The same objects are subtle at standing height. The beach stone on a sloping shingle bed blends into the existing painted aggregate. At stream margins a dark flat stone can read more clearly than a small twig against sediment. The summit and the 845310 hillside show the angular variants. The higher bench contrast makes thin needles and leaf outlines harder to see than shells. In early checks a twig fork could miss the curved stem and some shell rims rode high. Moving the fork root toward the stem and lowering the rims improved the final close views. Driftwood still has fairly straight edges and the lower shadow settings can weaken contact cues.

The first scripted beach path ran out of supported ground. The finished camera path follows the shoreline. In the paired sequence the foreground forked stick and larger stones move across the frame faster than the far deposits. The meadow clip has extended quiet stretches interspersed with short fragments and damp moss. Sampled frames show the marks tracking the terrain through the turn. The six-second sequences cannot rule out brief late arrivals or cover every speed and terrain contact. Both MP4s were checked at 3200 × 900, 144 frames, six seconds each.
