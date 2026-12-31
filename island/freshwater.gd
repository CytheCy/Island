extends Node3D
## Session-local suppression of water over altered SDF support.
const Grid = preload("water_grid.gd")
const Queries = preload("../production/queries.gd")
var grid: Grid
var tiles := {}
var hidden := {}
var batches := {}
var material := ShaderMaterial.new()
var queries: Queries
var bits := PackedByteArray()
var offsets := {}
var rebuild_us := 0


func setup(plan: RefCounted, probes: Queries, saved: PackedByteArray) -> void:
	var start := Time.get_ticks_usec()
	grid = plan.water
	queries = probes
	material.shader = preload("freshwater.gdshader")
	bits = saved.duplicate()
	bits.resize((grid.quads.size()+7)>>3)
	for k in grid.quads:
		var j := offsets.size()
		offsets[k] = j
		if bits[j>>3]&(1<<(j&7)):
			hidden[k] = true
		var tile := k & ~30735 # clear low four bits of each coordinate
		if not tiles.has(tile):
			tiles[tile] = []
		tiles[tile].append(k)
	for tile: int in tiles:
		var batch := MeshInstance3D.new()
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.material_override = material
		batch.visibility_range_end = 640 if plan.version>=4 else 240
		add_child(batch)
		batches[tile] = batch
		_mesh(tile)
	print("WATER mesh_us ",Time.get_ticks_usec()-start," tiles ",tiles.size()," quads ",grid.quads.size()," suppressed ",hidden.size())


func _mesh(tile: int) -> void:
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var flow := PackedVector2Array()
	var indices := PackedInt32Array()
	for k: int in tiles[tile]:
		if hidden.has(k):
			continue
		var a := grid.quads[k]
		var dir := Vector2(a[0]+a[4]-a[2]-a[6],a[0]+a[2]-a[4]-a[6]).normalized()
		var start := vertices.size()
		for j in 4:
			var p := Grid.position(k+Grid.CORNERS[j])
			vertices.append(Vector3(p.x,a[j*2],p.y))
			uv.append(Vector2(a[j*2+1],float(grid.ids[k]>0)))
			flow.append(dir)
		for j: int in [0,1,2,2,1,3]:
			indices.append(start+j)
	var mesh := ArrayMesh.new()
	if vertices.size():
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX] = vertices
		var normals := PackedVector3Array()
		normals.resize(vertices.size())
		normals.fill(Vector3.UP)
		data[Mesh.ARRAY_NORMAL] = normals
		data[Mesh.ARRAY_TEX_UV] = uv
		data[Mesh.ARRAY_TEX_UV2] = flow
		data[Mesh.ARRAY_INDEX] = indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	batches[tile].mesh = mesh


func sample(p: Vector2) -> Dictionary:
	return grid.sample(p,hidden)


func immersion(feet: Vector3, eyes: Vector3) -> Dictionary:
	var r := sample(Vector2(feet.x,feet.z))
	var depth: float = r.water_surface-feet.y if r.body_id else 0.
	r.feet = depth>0.
	r.body = depth>.9
	r.camera = r.feet and r.water_surface>eyes.y
	return r


func invalidate(region: AABB) -> void:
	var begin := Time.get_ticks_usec()
	var dirty := {}
	var blocks := {}
	for z in range(floori(region.position.z/2)-1,ceili(region.end.z/2)+1):
		for x in range(floori(region.position.x/2)-1,ceili(region.end.x/2)+1):
			var k := Grid.key(Vector2(x,z)*2)
			if not grid.quads.has(k):
				continue
			var changed := _changed(k,blocks)
			if changed==hidden.has(k):
				continue
			var j: int = offsets[k]
			bits[j>>3] ^= 1<<(j&7)
			if changed:
				hidden[k] = true
			else:
				hidden.erase(k)
			dirty[k & ~30735] = true
	for tile: int in dirty:
		_mesh(tile)
	rebuild_us = Time.get_ticks_usec()-begin


func _changed(k: int, blocks: Dictionary) -> bool:
	var p := Grid.position(k)
	var data := grid.quads[k]
	var lo := INF
	var hi := -INF
	for j in 4:
		lo = minf(lo,data[j*2]-data[j*2+1])
		hi = maxf(hi,data[j*2])
	for x in range(int(p.x*2),int(p.x*2)+5):
		for z in range(int(p.y*2),int(p.y*2)+5):
			for y in range(floori(lo*2)-1,ceili(hi*2)+2):
				var v := Vector3i(x,y,z)
				var origin := Queries.World.block(v)*16
				if not blocks.has(origin):
					blocks[origin] = [queries._read(origin,true),queries._read(origin,false)]
				var pair: Array = blocks[origin]
				var u := v-origin
				if not pair[1] or absf(pair[0].get_voxel_f(u.x,u.y,u.z,Queries.SDF)-pair[1].get_voxel_f(u.x,u.y,u.z,Queries.SDF))>.015:
					return true
	return false
