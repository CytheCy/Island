# Stage 4A.1 · Salish in the game

[Report](STAGE_04A1_REPORT.md) · [Palette](SALISH_PALETTE.md) · [Sky construction](DISTANT_MAINLAND.md) · [Timing and angular measurements](STAGE_04A1_BENCHMARKS.md)

## Matched landscapes

Read left to right from Original Stage 3D to Natural Pacific Northwest, Painterly Hybrid and Salish. Full lighting includes the style's sky, fog and sun. The second series holds Stage 3D lighting constant. The [additional plate](salish/accents.jpg) compares Storybook warmth and Detailed Voxel marks against Salish.

| Subject | Complete treatment | Common daylight |
|---|---|---|
| Meadow, dry hillside, damp ground, agricultural valley | [Pasture](salish/full-pasture.jpg) | [Pasture](salish/material-pasture.jpg) |
| Shore, harbor, beach | [Coast](salish/full-shore.jpg) | [Coast](salish/material-shore.jpg) |
| Summit, exposed cliff, ledges, ridge | [Highlands](salish/full-highlands.jpg) | [Highlands](salish/material-highlands.jpg) |
| Lake and streams | [Water](salish/full-water.jpg) | [Water](salish/material-water.jpg) |
| Close grass and excavation | [Underfoot](salish/full-underfoot.jpg) | [Underfoot](salish/material-underfoot.jpg) |
| Full island | [Overview](salish/full-overview.jpg) | [Overview](salish/material-overview.jpg) |

All 28 unique POSE lines exactly matched the [Stage 4A capture set](VISUAL_COMPARISON.md), including transforms, 72° vertical field of view, viewer request and 1600 × 900 resolution. The runner checks unchanged pose and mesh count within each row. The complete local set has 336 PNGs across six styles, two lighting modes and eight automatic v4 islands. The contact sheets select columns from those renders. Water animation continues during switches.

| Seed | Reference cameras | What to look for |
|---|---|---|
| 155 | Valley, Pond, Meadow | Smaller changes of green and olive cross the meadow. The pond center is bluer than Natural's. |
| 158 | Shore, Close, Meadow, Creek, Excavation, Summit, Overview | Darker sheltered ground retains value changes. The radial-looking strokes on the crown recede. The stream still splits over deposited material. |
| 845305 | Cliff, Rock, Ridge, Valley | Cool slate separates the bluff from its grassy cap. The stepped pyramid, regular shelves and dotted joints remain under both lights. Retain these references for Stage 4C. |
| 845306 | Wetland, Creek, Beach, Close | The bank loses the long parallel brush marks. A straight irrigation-like channel and angular waterline remain. |
| 845310 | Dry, Cliff | Straw breaks into olive and brown-green patches. Bright terrain can still lose detail in the sun. |
| 845530 | Harbor, Beach | Deep water, local shallows and sand read separately. The broad shelf estimate cannot follow edits precisely. |
| 845571 | Pond, Shore, Excavation, Overview | The blue lake stands out against its margins. Salish reveals stone beneath the circular patch of ocean seen in the comparison cuts. |
| 845643 | Summit, Close | Broken washes replace long stripes. The physical slope and some small grid creases are still visible. |

The two cut cameras share three temporary digs, each 3 m in radius. The diagnostic Overview keeps the 2,048 m request and 0.00005 fog density used by Stage 4A. It understates normal haze. Neither test edits a player's world.

## Horizon gallery

![The three eastern profiles, cropped at the native pixel scale](salish/skyline.jpg)

Each compass sheet has a beach, elevated coast and principal summit. Rows progress clockwise from north in 45° steps. The east-coast sites face inland in some directions. A visible hill to the west there belongs to the island.

| Study | Game captures |
|---|---|
| All eight bearings | [158](salish/158.jpg) · [845305](salish/845305.jpg) · [845530](salish/845530.jpg) |
| East, four visibility levels | [Beach](salish/beach.jpg) · [Bluff](salish/bluff.jpg) · [Summit](salish/summit.jpg) |
| Inland occlusion | [Valley, meadow and ridge](salish/inland.jpg) · [Opposite shore](salish/bay.jpg) |
| Direction check over western ocean | [Off, default and deliberately turned west](salish/west.jpg) |
| Perspective and stability | [55°, 72° and 100°](salish/fov.jpg) · [Six frames of the walking camera turn](salish/turn.jpg) |

Visibility is 0, 0.25, 0.8 and 1. The stronger test also raises contrast to 1.65. The recommended setting leaves subtle overlap at the center and fades before the sector ends. The west diagnostic deliberately moves the range to bearing 270° for its third column. The factory bearing is always 90°. Use the full-size skyline strip when judging the faintest detail.

## Reproduce

Run one visible window at a time from the repository root. The last command uses the existing Pillow and DejaVu Sans gallery tools. It assembles sheets and checks projected height, heading, occlusion, motion and field of view from source pixels.

```bash
TAG=-a1 ./tests/art.sh salish 0
TAG=-a1 ./tests/art.sh horizon 0
TAG=-a1 ./tests/art.sh west 0
python3 tests/salish_gallery.py
```

Files are in `docs/salish/` with local originals in `benchmarks/salish/`. For one row use `ART_VIEWS=Excavation ./tests/art.sh salish 845571`. The [runner](../tests/art_study.gd) and [gallery builder](../tests/salish_gallery.py) use only game output.
