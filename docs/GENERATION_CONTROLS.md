# Generate New Island

[Seed 155](character/preview.jpg) · [Adjusting a locked coast](character/controls.jpg) · [Comparing two variations](character/compare.jpg) · [3D relief](character/preview-relief.jpg)

Enter a name and signed world seed. Generate applies changes. Random island starts fresh. The previous chart remains visible during an update and entry stays disabled. Click near a shore marker to choose a landing, zoom with the wheel and pan with right or middle drag. Gold marks the current selection. Start exploration uses the displayed plan. Save with F5 after entering.

The landing marker is a request. Live collision and capsule clearance can rule out a promising chart location. Stage 4A searches loaded ground out to 24 m, then asks before trying another shore. See [the seed 158 field check](PLACEMENT_SUITABILITY.md#field-checks).

Previous and Next retain up to eight charts. Compare opens a scrolling grid. Select a card to explore or edit. A new request from an older chart replaces forward history. Inactive entries release water geometry and compress drainage arrays. The chart, geology and compact regional access data stay resident. Restoring a history item rebuilds its sparse grid synchronously. See [recipes](GENERATION_RECIPES.md) for permanent favorites.

## Advanced tendencies

Scroll within Coast, Rock and Water. The left stop means Auto. Move right to increase, check a box to preserve an input during a reroll. See [locks](GENERATION_LOCKS.md). The following indices are the portable parameter order grouped by purpose.

| Group | Increasing effects |
|---|---|
| Shape | 0 elongation, 22 spine direction from −180° to 180°, 23 taper asymmetry, 24 bend and irregularity |
| Coastline | 1 coastal noise amplitude, 2 bay cuts, 3 peninsula reach and count, 4 cliffs, 5 beach prevalence, 6 offshore outcrops |
| Geology | 7 summit height, 8 prominence, 9 anchor toward coast, 10 ruggedness, 11 folds, 14 exposure, 15 scarp steepness behind shore, 25 secondary hills, 33 regional contrast |
| Countryside | 12 valley width, 13 lowlands, 26 rolling relief, 27 agricultural benches and deeper soil |
| Water | 16 moisture, 17 channel supply and branches, 18 retention, 19 wetlands, 20 erosion, 21 geological weathering, 28 pond quota, 29 lake search and depth |
| Development | 30 harbor shelter under Coast, 31 village and 32 rural bench influence under Rock |

Development inputs modify tendencies only. A high setting makes no promise of a specific site. Weathering uses the water domain because it runs with erosion. Housing, farming and transport remain future work.

## Map

The default shaded chart includes nearshore depth, relief, beaches, flowing and seasonal channels, pools and wetland wash. The selector retains the [earlier diagnostics](ISLAND_PREVIEW.md) and adds regional hardness, elevation, slope, freshwater focus, exposure, agriculture, settlement, access, harbor terraces and 3D relief. Most scalar overlays run dark to light. Hardness runs teal to ochre. Harbor rings and route colors are explained below the chart.

3D relief is an on-demand orthographic view with an unshaded chart texture on 256² vertices at 16 m spacing. True heights use the plan with ocean clamped to zero and sampled pond levels. Drag to orbit, wheel to zoom and double-click to reset. Return to the chart to select a landing. The viewport redraws on interaction, uses no voxel blocks and omits ledges, channel cuts, edits and actual collision. Narrow shores can differ from both the 8 m chart and streamed terrain.
