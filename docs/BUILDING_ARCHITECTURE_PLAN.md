# Building and interior plan

Reserve house generation and art for a dedicated phase. First define a deterministic parcel ID and independent building, room and furnishing seeds. A compact layout records footprint, foundation, story heights, envelopes, entrances, windows, portals and utility attachments. Validate slope, excavated support, clearance, water and access on live terrain before committing a footprint. Save layout version, structural edits, fixtures, removed defaults and possessions separately.

| Interest | Resident representation |
|---|---|
| Distant | Block silhouettes, roofline and window color in spatial batches |
| District | Recognizable walls, roof masses and porch geometry using shared material atlases and repeated modules |
| Near | Detailed foundation, doors, trim, windows, stairs, nearby exterior collision and selected lights |
| Visible through openings | Preload the connected room shell, large furniture silhouettes and light state. Traverse door and window portals clipped to the view, with a depth and room cap. |
| Occupied | Current room, adjoining circulation and likely next room. Detailed furniture, appliances, interaction, occupants, local collision and navigation links. |

Cache by building and floor. Close portals on opaque doors, use occlusion conservatively and retain necessary exit paths. Never remove visible rooms abruptly behind clear glass. Decouple exterior distance from occupancy, retain a hysteresis ring around entrances and stage large uploads before door opening. Transfer object ownership independently of room eviction. Bind interior links to the exterior route revision. Use emissive surfaces and a small ranked light set with rare shadows, then measure night views through overlapping windows.

D/E vary exterior submissions. F has partitions, a ceiling, furnishings, one shadowed local source and nearby movement. These are stress inputs. There is no portal culler, real glazing, finished layout, furniture logic, resident lighting solution or architectural style.
