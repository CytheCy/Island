extends RefCounted
## One assignment. Progress is a pure function of world time on an 8 m access path.
var id := 1
var route := PackedVector3Array()
var departure := 0
var blocked_at := -1
var visual: MeshInstance3D
var activations := 0
var releases := 0


func expected(now: int) -> Vector3:
	var elapsed := maxi(0,(blocked_at if blocked_at>=0 else now)-departure)
	var segment := minf(elapsed/2000.,route.size()-1)
	var i := floori(segment)
	return route[i].lerp(route[mini(i+1,route.size()-1)],segment-i)


func release() -> void:
	if is_instance_valid(visual):
		visual.free()
		releases += 1
	visual = null


func update(root: Node3D, viewer: Vector3, now: int, support: Callable) -> void:
	var p := expected(now)
	if viewer.distance_to(p)>18. or blocked_at>=0:
		release()
		return
	var floor_y: float = support.call(p)
	if not is_finite(floor_y):
		release()
		return
	if not visual:
		visual = MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(.65,.8,.85)
		visual.mesh = box
		root.add_child(visual)
		activations += 1
	visual.global_position = Vector3(p.x,floor_y+.4,p.z)


func snapshot() -> Array:
	return [1,id,route,departure,blocked_at]


func restore(data: Array) -> void:
	assert(data[0]==1)
	release()
	id = data[1]
	route = data[2]
	departure = data[3]
	blocked_at = data[4]
