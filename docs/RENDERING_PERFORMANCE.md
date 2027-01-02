# Salish rendering · Stage 4C.2

[Open the paired screenshots](streaming/paired.jpg). Left is the original checkout, right is the revised stream. Both use Salish Medium on seed 158, 72° FOV, 1,024 m viewer, full resolution and Compatibility. The three poses come from the same view definitions. Run `python3 tests/world/lab.py render --off --capture`. The output prefix in benchmarks/world identifies three lossless PNGs and the JSONL. The review sheet is reduced and JPEG encoded. Compare source RGB pixels for quantitative checks.

The complete Close frame was byte-identical in RGB. Mean absolute differences per 8-bit channel were 0.0068 / 0.0064 / 0.0056 at Shore and 0.0568 / 0.0539 / 0.0527 at Rock. Differences were confined to the sea band at Shore and lower-left water region at Rock, consistent with time-varying wave phase. The horizon, including the faint eastern mainland, has the same source and settings. This small sample cannot establish parity at every material seam or during streaming.

## Controlled omissions

[Render fixture](../tests/world/render.gd), uncapped, 32 warm frames then 160 timed intervals, after all three queues settle. Medians in ms for the revised build. Only the named feature changes within each column. The original material is reinstated between shader experiments. Full includes a screenshot immediately before timing. Repeat has no readback. Both measure the process loop. The camera and coverage differ across columns.

| Omitted or changed | Close | Shore | Rock |
|---|---:|---:|---:|
| Full | 7.219 | 4.814 | 5.027 |
| Small ground batches | 4.398 | 3.332 | 4.625 |
| Independent rocks | 4.727 | 3.947 | 5.192 |
| Sun shadows | 5.222 | 3.488 | 4.838 |
| Ocean | 5.097 | 4.277 | 6.066 |
| Freshwater transparency | 5.562 | 3.775 | 5.236 |
| Sky background | 5.288 | 3.627 | 5.120 |
| Terrain stone finish | 5.512 | 3.368 | 4.289 |
| Near texture detail | 4.050 | 3.032 | 4.017 |
| Broken contact blend | 5.067 | 3.825 | 4.505 |
| Flat terrain fragment using vertex tint | 3.379 | 2.898 | 2.927 |
| Whole terrain | 1.700 | 1.538 | 1.366 |
| Repeat full | 5.506 | 4.727 | 5.917 |

The largest consistent sensitivity is terrain shading. A flat fragment retains geometry but removes map reads, normal work and material layering together. Removing terrain also changes occlusion and overdraw. Ocean removal can expose shaded seabed. Freshwater is sparse in these views. The order effect is too large for precise small-pass attribution. Replacing shaders also invalidates compiled variants. Warm-frame totals include preparation, compilation and ordinary frames, and do not isolate compilation. Linux DRM counters describe all work submitted by the client. No exclusive GPU counter or overdraw heatmap is claimed.

## Changes and deferred work

The vertex shader now skips three palette fetches and accumulation for exactly zero mix weights. All nonzero weights retain order. No texture resolution, near distance, shadow setting, transition mask, fragment shading or terrain geometry changed. Terrain setup reads packed wetland and sediment data through local references. Independent boulders retain per-instance climate, individual culling and independent collision. A shared per-variant MultiMesh still batches small opaque objects. A material per boulder remains a cost. Batching rocks across cells would require preserving individual reach, variant colors and shadow eligibility. With only small differences when hiding them, that rewrite is deferred.

On the [five-view Medium run](STAGE_04C2_BENCHMARKS.md), uncapped throughput changed from 190.15 to 194.40 FPS. First harbor throughput was slightly lower. These results do not establish a general GPU improvement. No diagnostic omissions are available through ordinary game settings.

## Loose stone on 845305

The [three views of the same stone](streaming/contacts.jpg) use different azimuths with camera height checked against the local slope. The first inspection tried ±120° and put one camera below the terrain. Backface culling made the rock and surrounding debris look suspended. Those angles were rejected for judging placement. In the corrected trial slot (758, −821) had all five contacts within 1 cm on re-query. Of the rendered triangle vertices, 330 lay more than 1 cm below local terrain and 246 more than 1 cm above it. Counts include repeated face vertices. Excavation removed its owner and node, undo restored both, and redo removed them. No change to the approved embedding, overhang or deterministic neighbor rules was warranted by this example. Other boulders can still bridge local voids between discrete samples.

The separate v4 ground gallery matched 53 of 53 archived poses. Both side-by-side Sand and Close clips were regenerated in disposable output directories. Run `./tests/details.sh gallery` and `./tests/details.sh motion` separately for the standard outputs. The standard scripts update the selected sheets in docs/details.

### Cliff sample across ten islands

`ROCK_SITES=1 ./tests/world/contact.sh --headless` uses real v5 terrain, active collision owners and mesh vertices. After moving to each cliff and draining work it re-queries the five contacts and casts through transformed vertices until it finds points at least 1 cm on each side of the local surface. This is a geometry check. Only the 845305 graphical study above is a multi-angle inspection.

| Seed | 155 | 158 | 845305 | 845306 | 845310 | 845530 | 845571 | 845643 | 845626 | 723520 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Owners tested | 5 | 5 | 11 | 14 | 9 | 7 | 10 | 21 | 9 | 5 |

All 96 sampled meshes crossed the local surface. All 480 contact positions matched within 1 cm. A single vertical projection is ambiguous at stacked surfaces. This sample cannot exclude floating portions of multipart forms, or establish support at all distances and LOD transitions.

## Stage 4C.3 palette trial

The detailed shader mixes a small, fixed set of 13 linear pigments. Those values now come from the art definition as uniforms. A palette change still goes through presentation setup. Retain the shared image for data that really changes while the material is live. The diagnostic control substitutes the old texture read in the same shader. Compare the [near and shore](headroom/coast.jpg), [freshwater](headroom/water.jpg) and [geology](headroom/land.jpg) pairs alongside the [timing table](STAGE_04C3_BENCHMARKS.md). All use the existing Salish finish, geometric detail, ground objects and atmospheric distance.

The remaining material cost includes procedural noise, several distance fades, world-position samples of maps at different scales, the near relief normal, moisture and lighting. Moving the per-fragment wetness, world pattern or slope mask to vertices would interpolate it across coarse triangles. Dropping small blend weights would move material edges. Neither trade was needed. No extra quality permutation, alpha layer, larger atlas, automatic threshold or baked island texture was added.
