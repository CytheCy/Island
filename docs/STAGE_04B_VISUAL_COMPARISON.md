# Stage 4B · Salish field gallery

**A on the left** shows the original 4A.1 Salish ground. **B on the right** shows Stage 4B at Medium. Open a sheet at full size or use the [local comparison viewer](../benchmarks/ground/index.html) to slide between original PNGs. The [six-second walk and turn](../benchmarks/ground/walk.mp4) uses the same 144 camera poses in each half. These local links require the generated files in the working copy.

| Plate | Read the rows from top to bottom |
|---|---|
| [Meadow grass](ground/meadow.jpg) | 155 at eye level, 158 looking down, 845643 Close, 158 at 0.51 m |
| [Dry hillside](ground/dry.jpg) | 845310 landscape, downward and exposed coast |
| [Damp grass and wetlands](ground/wet.jpg) | 845306 wetland, ground at the same site and Close |
| [Soil](ground/soil.jpg) | Earth samples, deep meadow cut, shallow bank cut |
| [Sand](ground/sand.jpg) | Low-grade shores on 158, 845530, 157 and 160 |
| [Gravel](ground/gravel.jpg) | Shores on 158, 845530 and 160, followed by the shingle study |
| [Mixed beaches](ground/mixed.jpg) | 845530 harbor, 158 landing, two elevated beaches, 157 landing |
| [Freshwater margins](ground/freshwater.jpg) | 158 bank and channel, 845306 channel, 155 pond and 845571 lake |
| [Material contacts](ground/contacts.jpg) | 845305 rock close and elevated, then grass, sand and stream samples |
| [Excavation](ground/excavation.jpg) | 158 and 845571 original excavation cameras, 158 beach and creek cuts |
| [Forest floor prototypes](ground/woodland.jpg) | Topsoil across the lab section, then moss, needles, leaf litter and bark |
| [Distant countryside](ground/distance.jpg) | Valley, ridge, summit, lake and diagnostic overview |
| [2880 × 1800](ground/native.jpg) | 158 turf, 845530 sand and gravel, 158 excavation |

## Reading the results

* Underfoot, the square tint steps of 4A.1 give way to clusters of angular strokes. The dry slope still catches strong yellow light. A thin brown streak in the first 845310 test came from applying a steep face classification to a narrow triangle. The revised material trusts the smooth normal on gentle land. The 158 section shows the separate steep-cut behavior.
* Sand carries a fine, broken grain with small curved ripple patches. Higher-grade gravel shifts toward tan, gray and slate fragments. Mixed shingle starts to read as a wash at grazing angles. Repeated tile shapes are easiest to seek out on long uniform beaches.
* The 158 creek loses much of its bright sediment ribbon. There is still a dark double channel. The straight reach on 845306 and the angular suppression gap beside the test cut are geometry and water limits. A blue patch at the bottom of the sand cut is the existing ocean plane at Y = 0.
* The woodland comparison demonstrates a proposed floor on an isolated lab mesh. Its location has no assigned forest. The slope and vertical section make it easier to see where the surface layer ends. There are no scatter meshes.
* The moving camera advances roughly ten meters over 158's meadow, dips, then turns quickly. The main patches and strokes track the landscape. Fine detail loses definition toward grazing angles. The clip demonstrates one short trajectory, with JPEG readback and video compression. Use the [traversal measurements](STAGE_04B_BENCHMARKS.md) for frame pacing.

## Capture contract

The runner uses the [original site list](../art/views.gd) and [reference series](../tests/art_study.gd). For a given row both sides share the camera transform, 72° vertical field of view, resolution, settled terrain, water state, illumination and viewer request. Shader time is held across still pairs. The normal request is 1,024 m. Overview preserves the original diagnostic request of 2,048 m and reduced fog. The original cuts use three overlapping radius-3 m digs. The two new cuts use one radius-2 m dig each. All operations use temporary worlds.

The extra downward cameras start 1.68 m above the original sampled terrain, except Near at 0.51 m. Sand and Gravel seek different grades around 1.5 m elevation. The bank targets use the nearest south edge of an active quad. The added seeds 157 and 160 extend the coastal comparison. The gallery builder checks the 28 original POSE records when the archived 4A.1 log exists. The six developer sections use an isolated cross section with uniform test lighting and controlled environmental gradients.

Full frames are in `benchmarks/ground/{full,native}-<seed>-<site>-{0,1}.png`. Stage 4A.1 is 0 and Stage 4B is 1. The local viewer includes extra views beyond the selected rows. The walking frames use `motion-<side>-<frame>.jpg`. The grouped sheets in `docs/ground/` use the complete camera rectangles. The full-size originals and video follow the repository's local benchmark convention.

## Reproduce

Run one visible window at a time. Pillow and DejaVu Sans assemble the sheets. The motion encoder uses FFmpeg with drawtext and libx264.

```bash
./tests/ground_benchmark.sh gallery
./tests/ground_benchmark.sh motion
# Optional single pair
ART_VIEWS=DryFoot ./tests/art.sh ground 845310
```

To relabel existing captures without opening a window, run `python3 tests/ground_gallery.py`. For direct in-game inspection see [Ground Materials](GROUND_MATERIALS.md).
