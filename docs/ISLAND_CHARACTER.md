# Salish v4 island character

Use a new instance of `island/character.gd` per request. Call `generate(world_seed, overrides)` on a worker. The four optional integer fields coast_seed, geo_seed, hydro_seed and character_seed each follow the world key when omitted. Inputs are signed 32-bit. Pass either an empty array or 34 finite numbers. −1 means Auto, 0 through 1 are explicit fractions. The [controls table](GENERATION_CONTROLS.md) gives the stable order. Save the resolved settings before proposal relaxation. Never feed the relaxed values back into the proposal loop.

## Continuous tendencies

Each automatic value gets a draw at its domain seed, label trait and parameter index using World.derive. Independent character draws describe maritime influence, rock resistance, uplift, climate, openness and storage. Open country blends 65% country with 35% inverse uplift. Supply blends 60% climate with 40% storage. For linked parameters clamp 0.61 times local draw plus 0.65 times bias minus 0.13 to the unit interval. Unlinked parameters such as orientation and lakes use their local draws. Explicit overrides replace individual results without moving another draw.

This correlates bays with limbs and shelter, rocky cliffs with inland outcrops, uplift with ridges and satellite hills, and wet winters with runoff and retention. Broad valleys can still occur on high islands. The two strongest descriptive labels come from continuous settings and measured components, marsh area and lakes. Balanced denotes a weak maximum. These summaries have no effect on generation.

## Geometry

The v4 proposal keeps the v1 curved spine, independent cuts and limbs, area scaling, component cleanup and bounded retry policy. It adds direct spine direction, asymmetric taper strength, variable bend and shore noise frequency, an extended first limb, a deeper inlet and up to seven attempted outcrops. Offshore exposure and shelter modify grade. A short extra low-pass step near shore precedes the original sign clamp. The 8 m mask stays independent of geology and water. Strong elongation can still be attenuated by the 3,750 m scratch span and the final 96 m margin.

Adjust main uplift length and width with prominence. Normalize upper heights to a target of 78–200 m. A soft lower envelope replaces clipped valley floors. Secondary hills, rolling noise, geological resistance and valley cover vary independently. See [regional geography](REGIONAL_GEOGRAPHY.md). Ledge phase now varies with regional rock and a longer wave. A rounded quadratic recess replaces the sharp triangular seam in v4. The 0.5 m native SDF and editable material registry remain in force.

## Water

A temporary height copy filters convexities and pits by at most 45 cm inland for the first accumulation pass. The original heights are restored before bounded erosion. Final D8 flow uses actual post-erosion samples. Rain responds to aspect and resistance. Low, gentle, damp ground and troughs gain pooling with wetland tendency. Wetland classification remains distinct from surface water.

Retain small v3 pools up to the separate pond quota. With lakes at least 70% and retention plus moisture at least 0.99, inspect up to 14 supplied inland sinks. A height-ordered frontier climbs adjoining hollows until reaching lower ground or the outer apron in another catchment. Bound the frontier search to about 2,100 discovered samples per sink. The maximum intervening height sets a spill estimate. Reserve 22 cm, cap nominal depth by the lake setting and scale by local rain and retention. Flood below this level, require at least one meter of depth, 157–781 cells and combined terminal drainage at least 1.6 times the wet footprint. Accept at most one large lake. Internal sinks can share a level. This is a local spill approximation. It does not prove a watertight sub-grid perimeter or simulate seasonal overflow.

When stream tendency reaches 36%, selected wet trunks may gain a secondary branch at a shared flow cell. Start widths taper over five steps. The existing sparse 2 m grid, quad suppression and undo behavior continue. Seasonal deposits reach slightly farther across their banks. The display radius rises from 240 to 640 m. Occlusion by simplified terrain can still break distant ribbons.
