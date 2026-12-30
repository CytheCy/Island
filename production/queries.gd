extends RefCounted

const World = preload("world.gd")
const Materials = preload("materials.gd")
const SDF := VoxelBuffer.CHANNEL_SDF
const IDS := VoxelBuffer.CHANNEL_INDICES
const WEIGHTS := VoxelBuffer.CHANNEL_WEIGHTS
const MASK := (1<<SDF)|(1<<IDS)|(1<<WEIGHTS)
var volume: VoxelLodTerrain
var tool: VoxelTool
var bounds: AABB


func _init(terrain: VoxelLodTerrain, area: AABB) -> void:
	volume = terrain
	tool = terrain.get_voxel_tool()
	bounds = area


func _read(origin: Vector3i, original: bool) -> VoxelBuffer:
	var data := VoxelBuffer.new()
	data.create(16,16,16)
	if not original:
		if tool.is_area_editable(AABB(Vector3(origin),Vector3.ONE*16)):
			tool.copy(origin,data,MASK,false)
			return data
		var code := volume.stream.load_voxel_block(data,World.block(origin),0)
		if code==VoxelStream.RESULT_BLOCK_FOUND:
			return data
		if code==VoxelStream.RESULT_ERROR:
			return null
	volume.generator.generate_block(data,origin,0)
	return data


func _sample(data: VoxelBuffer, local: Vector3i) -> Array:
	var d := data.get_voxel_f(local.x,local.y,local.z,SDF)
	var ids := data.get_voxel_v(local,IDS)
	var weights := data.get_voxel_v(local,WEIGHTS)
	var best := -1
	var material := 0
	for i in 4:
		var weight := (weights>>(4*i))&15
		if weight>best:
			best = weight
			material = (ids>>(4*i))&15
	return [d,material if d<0 else 0,ids,weights]


func point(p: Vector3, original := false) -> Dictionary:
	if not World.contains(bounds,p):
		return {}
	var v := World.cell(p)
	var origin := World.block(v)*16
	var data := _read(origin,original)
	if not data:
		return {}
	var s := _sample(data,v-origin)
	var changed := not original and s!=_sample(_read(origin,true),v-origin)
	return {"solid":s[0]<0,"material":s[1],"modified":changed,"above_sea":p.y,"sdf":s[0]}


func elevation(p: Vector2, original := false) -> float:
	var v := World.cell(Vector3(p.x,bounds.end.y-World.STEP,p.y))
	if not World.contains(bounds,Vector3(p.x,bounds.position.y,p.y)):
		return NAN
	var above := 1.0
	var bottom := World.cell(bounds.position).y
	while v.y>=bottom:
		var origin := World.block(v)*16
		var data := _read(origin,original)
		if not data:
			return NAN
		while v.y>=maxi(origin.y,bottom):
			var d := data.get_voxel_f(v.x-origin.x,v.y-origin.y,v.z-origin.z,SDF)
			if d<0:
				return (v.y+d/(d-above))*World.STEP
			above = d
			v.y -= 1
	return NAN


func surface(p: Vector2, original := false) -> Dictionary:
	var h := elevation(p,original)
	if not is_finite(h):
		return {}
	var dx := elevation(p+Vector2.RIGHT*.5,original)-elevation(p-Vector2.RIGHT*.5,original)
	var dz := elevation(p+Vector2.DOWN*.5,original)-elevation(p-Vector2.DOWN*.5,original)
	if not is_finite(dx):
		dx = (elevation(p+Vector2.RIGHT*.5,original)-h)*2 if p.x<0 else (h-elevation(p-Vector2.RIGHT*.5,original))*2
	if not is_finite(dz):
		dz = (elevation(p+Vector2.DOWN*.5,original)-h)*2 if p.y<0 else (h-elevation(p-Vector2.DOWN*.5,original))*2
	var normal := Vector3(-dx,1,-dz).normalized()
	var sample := point(Vector3(p.x,h-.001,p.y),original)
	if sample.is_empty():
		return {}
	sample.elevation = h
	sample.normal = normal
	sample.slope = normal.angle_to(Vector3.UP)
	sample.placeable = h>0 and sample.slope<0.35 and sample.solid
	sample.vegetation = sample.placeable and Materials.properties(sample.material).vegetation
	sample.modified = sample.modified or (not original and h!=elevation(p,true))
	return sample


# Sparse LOD0 probes. Keep the plan and the edited surface explicitly separate.
func geology(p: Vector2, plan: RefCounted) -> Dictionary:
	var current := surface(p)
	if current.is_empty():
		return {}
	current.original_elevation = elevation(p,true)
	current.planning = plan.query(p)
	current.drainage = Vector2(current.normal.x,current.normal.z).normalized()
	return current
