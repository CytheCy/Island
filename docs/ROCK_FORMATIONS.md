# Rock formations

## Ownership

Mountains, resistant shoulders, coastal ledges, undercuts, fractured flanks, low domes and protruding bedrock are signed terrain. All edits go through the production brush and history. Loose blocks, erratics, split stones and talus are [seeded objects](BOULDER_GENERATION.md) with separate [support and collision](ROCK_COLLISION.md). Ground Details retains the small, non-colliding fragments. There is no third terrain representation.

Only a new v5 procedural visit receives the additional physical obstacles. The shared Salish [stone finish](ROCK_MATERIALS.md) is a presentation choice across generator versions. The other styles, Original, the 4A.1 shader comparison, the mainland, synthetic terrain, Cedar Cove and Terrain Lab retain their existing paths. The units remain meters, Y up, 0.5 m finest spacing, 16³ data blocks, 32³ mesh blocks, six clipbox levels and a 1,024 m request on ordinary islands.

## Inspection

Open F8 on an island and scroll to Geology. Choose a family to see ten forms under one light. Variant −1 shows all ten. Select 0–9 for a close view. Palette −1 uses the regional assignment. Geometry 0–2 controls complexity, Shadows 0–2 controls casting, and the weathering, mineral, lichen and fracture sliders affect the shared finish. Close F8 to resume rendering. Brackets move between families and R returns to walking. Use G to compare the earlier physical ground layer separately.

On v5 the independent rock switch and density are visual inspection controls. Collision stays live even when an obstacle is hidden. Restore density to 1 and show independent rocks before walking. Collision shows orange convex edges. Supports shows green contact markers on active colliders. LOD shows teal near, gold middle and rust far. These displays use the existing viewer. They do not regenerate the island. Changing graphics quality never changes which rocks block movement. The lab controls are visit-local and are excluded from presets and checkpoints.

## Boundaries

A single dipping weak band still reads as a long notch on some bluffs. Coarse sampling rounds outlines, especially along steep water edges. A rare peak can retain a pointed macro silhouette. The [comparison](STAGE_04C_VISUAL_COMPARISON.md) distinguishes the generated field, the independently supported blocks and the lab studies.
