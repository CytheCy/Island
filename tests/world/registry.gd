extends RefCounted
## Append-only synthetic IDs start at 1. Bins contain zero-based rows, never render handles.
const Regions = preload("regions.gd")
var grid := Regions.new(64)
var bins := {}
var position := PackedVector3Array()
var yaw := PackedFloat32Array()
var kind := PackedByteArray()
var state := PackedInt32Array()
var owner := PackedInt64Array()
var relations := {}
var changed := {}
var levels := {}
var pinned := {}
var entered := 0
var left := 0


func populate(counts: Array, focus := Vector3.ZERO) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 158
	for category in counts.size():
		for j in int(counts[category]):
			var p := Vector3(rng.randf_range(-1250,1250),0,rng.randf_range(-1250,1250))
			if j<16:
				p = focus+Vector3(j-8,0,j)
			kind.append(category)
			position.append(p)
			yaw.append(rng.randf_range(-PI,PI))
			state.append(0)
			owner.append(0)
			_insert(position.size()-1)


func _insert(row: int) -> void:
	var key := grid.cell(position[row])
	if not bins.has(key):
		bins[key] = []
	bins[key].append(row)


func move(id: int, p: Vector3) -> void:
	var row := id-1
	var old := grid.cell(position[row])
	position[row] = p
	if old!=grid.cell(p):
		bins[old].erase(row)
		if bins[old].is_empty():
			bins.erase(old)
		_insert(row)
	changed[id] = true


func nearby(p: Vector3, radius: float) -> Array:
	var rows := []
	for key in grid.cover(AABB(p-Vector3.ONE*radius,Vector3.ONE*radius*2)):
		if bins.has(key):
			for row: int in bins[key]:
				if p.distance_squared_to(position[row])<=radius*radius:
					rows.append(row)
	return rows


func classify(p: Vector3) -> void:
	var next := pinned.duplicate()
	for row: int in nearby(p,1000.):
		var id := row+1
		if pinned.has(id):
			continue
		var d := p.distance_to(position[row])
		var full := 75. if kind[row]==3 else 50.
		if levels.get(id,4)==0:
			full += 5.
		next[id] = 0 if d<=full else (1 if d<=150 else (2 if d<=400 else 3))
	for id: int in next:
		entered += int(next[id]==0 and levels.get(id,4)!=0)
	for id: int in levels:
		left += int(levels[id]==0 and next.get(id,4)!=0)
	levels = next


func step(row: int, tick: int) -> void:
	state[row] = (state[row]+tick+row)%100003
	yaw[row] = sin(state[row]*.01)


func snapshot() -> PackedByteArray:
	return var_to_bytes([1,position,yaw,kind,state,owner,relations,changed,pinned])


func restore(bytes: PackedByteArray) -> void:
	var data: Array = bytes_to_var(bytes)
	assert(data[0]==1)
	position = data[1]
	yaw = data[2]
	kind = data[3]
	state = data[4]
	owner = data[5]
	relations = data[6]
	changed = data[7]
	pinned = data[8]
	bins.clear()
	levels = {}
	for row in position.size():
		_insert(row)
