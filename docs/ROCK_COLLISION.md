# Rock collision

A v5 visit owns one StaticBody3D on layer 3 (mask value 4). The player scans it as well as the terrain. Terrain tools and ground-detail support keep using mask 1. The procedural spawn test checks both the floor ray and clearance capsule against both layers. The player mask is reset on leaving production.

Blocks at least 0.68 m long get collision within 20 m in three dimensions. This is independent of the graphics preset. Subthreshold pieces are decorative. The stream uses one owner per obstacle with one to three reusable convex hulls. It copies the mesh transform, including uniform scale, into that owner. The hull source is always Medium, even on Low or High. Separate hulls preserve the major gap between split masses. Shallow hollows, small chips and edges of the other complexity levels can disagree with a hull. A full triangle collider would cost more and introduce more edges for the controller. A single box would fill the visibly open gaps.

The streamer refreshes distance classifications on roughly one-meter moves. The landing gate waits for local scheduling and collision before releasing the existing capsule. Cell eviction drops owners together with their meshes. No free rigid bodies run. The 4B.1 objects keep their collision-free behavior. Hidden diagnostic objects still block motion.

Run `./tests/rocks.sh --headless` and `./tests/rocks.sh` for the two-process contact fixture. It checks a live ray on layer 3, relocation to the top, continued standing at all quality levels, eviction and return, editing and cleanup. The [endurance route](STAGE_04C_BENCHMARKS.md) includes a separate controller jump. The fixture cannot prove every candidate or angle safe, especially oblique approaches to cusps.
