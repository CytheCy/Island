extends RefCounted
## Conservative, local sea-plane exclusion. A complete ring of solid LOD0
## samples must separate the viewer's inland patch from open water.
const RADIUS := 12
const EDGE := RADIUS*4+1
var center := Vector2.INF
var dirty := true
var active := false


func invalidate(region: AABB) -> void:
	if region.position.y<=.5 and region.end.y>=-.5:
		dirty = true


func update(terrain: Node) -> void:
	var p: Vector3 = terrain.viewer.position
	var next := Vector2(p.x,p.z).snapped(Vector2(8,8))
	if not dirty and next==center:
		return
	center = next
	dirty = false
	active = false
	var plan: RefCounted = terrain.config.plan
	if plan.distance[plan.index(center)]>32.:
		var origin := Vector3i(int(center.x)*2-RADIUS*2,0,int(center.y)*2-RADIUS*2)
		var size := Vector3i(EDGE,1,EDGE)
		var brush: VoxelTool = terrain.brush
		if brush.is_area_editable(AABB(Vector3(origin),Vector3(size))):
			var slab := VoxelBuffer.new()
			slab.create(EDGE,1,EDGE)
			brush.copy(origin,slab,1<<VoxelBuffer.CHANNEL_SDF,false)
			active = closed(slab)
		elif absf(p.y)<24.:
			dirty = true
	var zone := Vector3(center.x,center.y,RADIUS if active else 0)
	terrain.waves.set_shader_parameter("enclosure",zone)


static func closed(slab: VoxelBuffer) -> bool:
	for i in EDGE:
		for edge in [0,EDGE-1]:
			if slab.get_voxel_f(i,0,edge,VoxelBuffer.CHANNEL_SDF)>=-.1 or slab.get_voxel_f(edge,0,i,VoxelBuffer.CHANNEL_SDF)>=-.1:
				return false
	return true
