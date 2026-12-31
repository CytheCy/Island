extends RefCounted
## Signed XZ keys shared by synthetic consumers. Live terrain retains its own viewer.
var edge: int
var revision := 0
var dirty := {}


func _init(meters := 32) -> void:
	assert(meters in [8,16,32,64,128])
	edge = meters


func cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/edge),floori(p.z/edge))


func cover(box: AABB) -> Array[Vector2i]:
	var keys: Array[Vector2i] = []
	var lo := cell(box.position)
	var hi := cell(box.end)
	for x in range(lo.x,hi.x+1):
		for z in range(lo.y,hi.y+1):
			keys.append(Vector2i(x,z))
	return keys


func invalidate(box: AABB, operation := "unknown", material := -1, margin := 4.) -> void:
	revision += 1
	for key in cover(box.grow(margin)):
		var change: Dictionary = dirty.get(key,{"bounds":box,"types":{},"materials":{},"updates":{}})
		change.bounds = change.bounds.merge(box)
		change.revision = revision
		change.types[operation] = true
		change.materials[material] = true
		change.updates.surface = true
		if operation!="paint":
			change.updates.support = true
			change.updates.navigation = true
			change.updates.water = true
		dirty[key] = change


func drain() -> Dictionary:
	var batch := dirty
	dirty = {}
	return batch
