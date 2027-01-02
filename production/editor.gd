extends RefCounted

signal changed(region: AABB)
const Queries = preload("queries.gd")
const World = preload("world.gd")
const OPS := ["dig","add","paint","level","smooth"]
var volume: VoxelLodTerrain
var brush: VoxelToolLodTerrain
var player: CharacterBody3D
var bounds: AABB
var past: Array[Array] = []
var future: Array[Array] = []
var locked := false
var viewer: VoxelViewer
var last_view := Vector3.INF
var settling := 6
var cpu_us := 0


func _init(node: VoxelLodTerrain, walker: CharacterBody3D, area: AABB) -> void:
	volume = node
	brush = node.get_voxel_tool()
	brush.channel = VoxelBuffer.CHANNEL_SDF
	player = walker
	bounds = area


# A developer camera can transfer directly, bypassing the walking
# relocation screen. During a cold clipbox replacement even a newly
# meshed block may still have older requests in flight.
func observe_viewer() -> void:
	if viewer.position.distance_squared_to(last_view)>24.*24.:
		settling = 6
	last_view = viewer.position
	if settling>0:
		settling = 6 if VoxelEngine.get_stats().tasks.values().max() else settling-1


func _snapshot(box: AABB) -> Array:
	var data := VoxelBuffer.new()
	data.create(int(box.size.x),int(box.size.y),int(box.size.z))
	brush.copy(Vector3i(box.position),data,Queries.MASK,false)
	return [box,data]


func _allowed(box: AABB, adds: bool) -> bool:
	if settling or viewer.position.distance_squared_to(last_view)>24.*24.:
		return false
	if locked or not bounds.encloses(AABB(box.position*.5,box.size*.5)):
		return false
	var body := AABB(player.position-Vector3(.4,0,.4),Vector3(.8,1.9,.8))
	if adds and body.intersects(AABB(box.position*.5,box.size*.5)):
		return false
	if not brush.is_area_editable(box.grow(4)) or not volume.is_area_meshed(box,0):
		return false
	# A cold LOD0 mesh may arrive before its coarser data. The pinned
	# extension skips missing destinations when cascading modified blocks.
	# Require all touched parents before taking history or writing anything.
	for lod in range(1,volume.lod_count):
		var edge := 16<<lod
		var first := Vector3i((box.position/edge).floor())
		var end := Vector3i((box.end/edge).ceil())
		for z in range(first.z,end.z):
			for y in range(first.y,end.y):
				for x in range(first.x,end.x):
					if volume.debug_get_data_block_info(Vector3(x,y,z),lod).loading_state!=2:
						return false
	return true


func _notify(box: AABB, start: int) -> void:
	cpu_us = Time.get_ticks_usec()-start
	changed.emit(AABB(box.position*.5,box.size*.5))


func history(redo := false) -> bool:
	var source := future if redo else past
	var destination := past if redo else future
	if source.is_empty():
		return false
	var start := Time.get_ticks_usec()
	var box: AABB = source.back()[0]
	if not _allowed(box,true):
		return false
	destination.append(_snapshot(box))
	brush.paste(Vector3i(box.position),source.pop_back()[1],Queries.MASK)
	_notify(box,start)
	return true


func apply(op: String, center: Vector3, radius: float, material := 1) -> bool:
	if op not in OPS or not center.is_finite() or not is_finite(radius) or radius<.75 or radius>3 or material<1 or material>9:
		return false
	var start := Time.get_ticks_usec()
	var c := center*2
	# Native paint extends one additional sample beyond the geometry.
	var r := radius*2
	var pad := Vector3.ONE*(r+3)
	var low := (c-pad).floor()
	var box := AABB(low,(c+pad).ceil()-low+Vector3.ONE)
	if not _allowed(box,op in ["add","level","smooth"]):
		return false
	past.append(_snapshot(box))
	if past.size()>16:
		past.pop_front()
	future.clear()
	match op:
		"dig","add":
			brush.mode = VoxelTool.MODE_ADD if op=="add" else VoxelTool.MODE_REMOVE
			brush.do_sphere(c,r)
		"level":
			brush.mode = VoxelTool.MODE_REMOVE
			var v := Vector3i(c.round())
			var span := roundi(r)
			brush.do_box(v-Vector3i(span,0,span),v+Vector3i.ONE*span)
			brush.mode = VoxelTool.MODE_ADD
			brush.do_box(v-Vector3i.ONE*span,v+Vector3i(span,0,span))
		"smooth":
			brush.smooth_sphere(c,r,1)
	if op in ["add","paint","level"]:
		brush.mode = VoxelTool.MODE_TEXTURE_PAINT
		brush.texture_index = material
		brush.texture_falloff = 1
		brush.texture_opacity = 1
		brush.do_sphere(c,r+1)
	_notify(box,start)
	return true
