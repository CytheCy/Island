# Freshwater surfaces and edits

Salish v3 refines the 8 m field to the v2 cubic midpoint grid at 4 m. At launch another linear midpoint pass makes a 2048² float height input. Sparse bed overrides address 2 m vertices. The graph still samples at 0.5 m and supports volumetric excavation. Extra height samples concentrate channel detail. They do not create a denser stored voxel world.

Stream segments shorten corners, vary bend with grade and vary width and incision with log contributing area. The previous fall adds depth below a drop. Dry channels receive shallower cuts. The flowing center is pinned at quarter intervals of each regional step to prevent gaps on steep turns. Near the sea the profile approaches zero. Retained water uses one level per basin. Springs mark moist hillside sources. Rocky drops exceeding a 42% grade and a rock threshold are counted as cascade steps. Several steps may belong to one cascade. There is no independent vertical waterfall or spray model.

Water uses shared height and depth at sparse lattice vertices. Quad triangles and queries use the same diagonal. UV stores depth and a flow flag. A second coordinate supplies local fall direction to moving ripples. Shallow edges fade to transparent. Water is grouped into 32 m mesh tiles, without shadows or collision, with a 240 m visibility limit to reduce overdraw and coarse-LOD mismatch. The original chart remains visible at much greater distances. A clipped quad edge, sediment boundary, tight bend or distant simplified bank can still show aliasing. The open ocean plane remains unchanged.

Foot immersion reduces walking speed to 76%, torso immersion to 48%. At more than 1.32 m or camera submersion the controller sends the walker through the existing collision gate at the first landing and posts a message. Home also recovers. No swimming or breathing simulation.

## Local response

On editor.changed inspect only overlapping water quads and a margin. Cache native 16³ original and edited buffers for the duration of the check. Compare signed distances in a column interval around the bed and water. A difference over 0.015 native SDF units suppresses the quad in queries and geometry. Rebuild only dirty tiles. Restoring support through undo can restore water. Material paint alone should leave the mask unchanged. The session stores one suppression bit per original quad in deterministic insertion order. See [checkpoint contract](TERRAIN_SAVE_FORMAT.md).

Removal can leave a dry rectangular gap. Filling hides affected water. Damming or diverting a stream cannot raise upstream water, reroute runoff, drain a whole pond or create a new lake. Excavations do not fill. Underground groundwater and watershed edits are outside this model. A brush well below the tested interval can leave the existing surface intact. The original 8 m environmental data remains stable. Future local simulation can replace the session mask behind the sample and invalidation interface.
