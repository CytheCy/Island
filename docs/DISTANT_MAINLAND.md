# The eastern mainland

## What was there

Cedar Cove has its own [three rings of decorative hills](../coast/coast.gd) at 130, 225 and 320 m. The [production scene](../production/terrain.gd) overrides setup and never calls the cove's `_horizon()`. The rings remain in the original benchmark.

On procedural islands in Stage 4A the volume supplies all land, including opposite sides of bays, the principal peak and outlying rocks. The plan's land mask distinguishes the principal component from smaller islets. The separate ocean plane and procedural sky provided no decorative mountains. Real ridges, the ends of streamed shores, coarse coast polygons and regular joints in the outcrop field can all affect the apparent skyline. There is no evidence of a second generated world. No land was removed or repositioned.

[Plan.point](../island/plan.gd) increases world X with chart column and Z with row. The [chart](../game/chart.gd) draws north up. North is −Z, east is +X. The camera's zero yaw looks north. A −90° yaw looks east. The [gallery](STAGE_04A1_VISUAL_COMPARISON.md) uses clockwise bearings and includes all eight principal directions.

## How it works

The [profile builder](../art/mainland.gd) takes the low 31 bits of the independent 32-bit domain `World.derive("art/mainland")`. A local noise source warps spacing and varies regional uplift, ridged spines, valleys and short shoulders in two different slices. The outer elevations taper irregularly and the pair shares a height normalization. The 1536 × 1 RGBA8 lookup stores the two profiles and their broad envelopes. It occupies 6,144 bytes of texels per presentation. Temporary CPU generation buffers, material metadata, driver alignment and shader caches are separate. The profile remains allocated when hidden to avoid repeated setup.

The [directional sky shader](../art/sky.gdshader) projects the world ray onto the horizontal bearing and its perpendicular. It evaluates an angle only in the forward half of a thin horizon strip, then samples the profile inside the selected sector. World direction stays fixed through turns and translations. Two feathered masks overlap inside the sky pass. Atmospheric extinction is stronger on the back ridge. The feet fade into horizon light and the sides taper over the outer 13% of the range on each end. There is no snow pass or transparent mountain geometry.

A low-polygon horizon mesh would need a draw, a placement policy relative to the far plane and an ocean intersection treatment. Generating several such meshes adds overlap and layer ordering concerns. Evaluating the complete procedural noise field per sky pixel would repeat the same work every frame. The lookup keeps the profiles adjustable and reuses normal sky occlusion behind opaque objects. The volume, collision, navigation, editing, camera near and far ranges and view request are untouched. The projection implies a distant range, with no measurable physical distance, motion parallax or curvature correction. A 2.7° summit corresponds to about 2.36 km of relief at a nominal 50 km.

## Adjustment

Select Ctrl+5, open F8 and scroll down. The common-lighting mode intentionally displays the original sky. Close F8 and press M to switch back to full lighting.

| Control | Factory value | Effect |
|---|---:|---|
| Mainland bearing | 90° | Clockwise from north |
| Mainland span | 96° | Nominal support from 42° to 138°. At least 264° remains clear at the default |
| Mainland height | 2.7° | Angular peak scale. The feather extends slightly beyond the silhouette |
| Mainland visibility | 0.8 | Set to 0 to hide the range, including in a future weather controller |
| Mainland contrast | 1 | Scales the contribution against the sky |
| Mainland fading | 1 | Exponential extinction and thickness of the mist at the foot |
| Mainland blue | 1 | Interpolates between the two [slate colors](SALISH_PALETTE.md) |
| Ridge complexity | 1 | Moves from broad envelope to broken skyline |
| Layer separation | 1 | Reduces the contrast of the farther ridge relative to the nearer one |

The 96° sector leaves north, south and west clear at the center of the view. Wide fields of view can include a sliver of the eastern sector near the side of a north- or south-facing frame. The west-facing sky remains open. Actual island terrain can block any direction. Future lighting and weather can modulate visibility, tint and fading together.

## Ocean and inland cuts

In the original summit captures the finite plane faded to one color below a differently colored sky. Salish continues the ocean below the geometric horizon in the sky shader. Both paths use the same exponential color ramp in downward ray angle. The 8,400 m plane fades toward that ramp over distance, reaching it at 1,370 m in ordinary play, inside the 1,536 m camera far distance. The special overhead diagnostic retains its own 10,000 m falloff. Water and the sky do not gain extra geometry. The smooth continuation cannot replace actual unstreamed shores or resolve distant water mesh clipping.

On 845571, three test digs reached below Y = 0 and exposed the unbroken ocean. [Enclosure](../art/enclosure.gd) checks a 24 m square on an 8 m snapped viewer grid. Its center must be over 32 m inland on the original plan. A live, editable 49 × 1 × 49 SDF slice at sea level must have a completely solid perimeter, including a small margin. If so, the Salish ocean shader discards fragments inside that square. Opening a path through the perimeter, losing the samples or approaching the coast keeps the normal plane. Sea-level edit notifications, including undo and redo, invalidate the check. No suppression record is saved.

This is a local visual correction. Large excavations, distant holes, an opening crossing the moving square, or a connection wholly below sea level need more information. Water can reappear as the viewer moves away. A sea-level perimeter alone cannot determine actual underground flooding. The correction leaves the water response, freshwater masks and gameplay queries unchanged. Hydrology work should eventually reconcile those cases.

See [measurements](STAGE_04A1_BENCHMARKS.md) for actual contrast, angular height, motion checks and cost.
