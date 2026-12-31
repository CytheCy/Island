extends SceneTree
## Compare actual graph outputs, before lighting, at the archived Rock anchor.
const Field = preload("../island/field.gd")
const Plan = preload("../island/character.gd")

func _initialize() -> void:
	var plan := Plan.new()
	for key: String in OS.get_cmdline_user_args():
		plan = Plan.new()
		assert(plan.generate(int(key)))
		print("PLAN ",key," ",plan.info.cliff," ",plan.info.summit)
		var anchor := Vector3i(plan.info.cliff*2.)
		for version in [4,5]:
			plan.version = version
			var gen := Field.new().island(plan)
			for lod in 4:
				_sample(gen,anchor,version,lod)
			if version==5:
				_boundaries(plan,gen,anchor)
				_claims(plan)
	quit()


func _sample(gen: VoxelGeneratorGraph, anchor: Vector3i, version: int, lod: int) -> void:
	var buffer := VoxelBuffer.new()
	buffer.create(35,35,35)
	var start := Time.get_ticks_usec()
	for j in 5:
		gen.generate_block(buffer,anchor-Vector3i.ONE*(17<<lod),lod)
	var elapsed := (Time.get_ticks_usec()-start)/5.
	var heights := {}
	var ids := {}
	var jagged := 0
	var total := 0
	for x in range(1,34):
		for z in range(1,34):
			var prev := 1.
			for y in range(34,-1,-1):
				var d := buffer.get_voxel_f(x,y,z,VoxelBuffer.CHANNEL_SDF)
				if d<0.:
					if y<34:
						var k := Vector2i(x,z)
						heights[k] = (y+d/(d-prev))*.5
						var id := buffer.get_voxel(x,y,z,VoxelBuffer.CHANNEL_INDICES)&15
						ids[id] = ids.get(id,0)+1
					break
				prev = d
	for k: Vector2i in heights:
		for dir in [Vector2i.RIGHT,Vector2i.DOWN]:
			if heights.has(k+dir) and heights.has(k-dir):
				total += 1
				jagged += int(absf(heights[k+dir]+heights[k-dir]-2.*heights[k])>.18)
	print("SDF ",version," lod ",lod," us ",elapsed," sharp ",jagged,"/",total," first ids ",ids)
	var mesher := VoxelMesherTransvoxel.new()
	mesher.texturing_mode = VoxelMesherTransvoxel.TEXTURES_MIXEL4_S4
	mesher.mesh_optimization_error_threshold = .006
	mesher.mesh_optimization_target_ratio = .42
	for simplify in [false,true]:
		mesher.mesh_optimization_enabled = simplify
		start = Time.get_ticks_usec()
		var mesh := mesher.build_mesh(buffer,[])
		print("MESH ",simplify," us ",Time.get_ticks_usec()-start," tris ",mesh.get_faces().size()/3.)


func _boundaries(plan: Plan,gen: VoxelGeneratorGraph,anchor: Vector3i) -> void:
	# A second compile and an adjacent block share the same near-surface
	# samples, including the packed material channels. Far values may clip.
	var again := Field.new().island(plan)
	var checks := 0
	var samples := 0
	var source := VoxelBuffer.new()
	var copy := VoxelBuffer.new()
	var adjacent := VoxelBuffer.new()
	for buffer: VoxelBuffer in [source,copy,adjacent]:
		buffer.create(17,17,17)
	for axis: Vector3i in [Vector3i.RIGHT,Vector3i.BACK]:
		var start := anchor-Vector3i.ONE*8-axis*8
		gen.generate_block(source,start,0)
		again.generate_block(copy,start,0)
		gen.generate_block(adjacent,start+axis*16,0)
		for x in 17:
			for z in 17:
				for y in 17:
					var v := Vector3i(x,y,z)
					var d := source.get_voxel_f(x,y,z,VoxelBuffer.CHANNEL_SDF)
					assert(is_finite(d))
					for channel in [VoxelBuffer.CHANNEL_SDF,VoxelBuffer.CHANNEL_INDICES,VoxelBuffer.CHANNEL_WEIGHTS]:
						assert(source.get_voxel_v(v,channel)==copy.get_voxel_v(v,channel))
						checks += 1
					if absf(d)>.99 or (x if axis.x else z)!=16:
						continue
					var q := v-axis*16
					assert(absf(d-adjacent.get_voxel_f(q.x,q.y,q.z,VoxelBuffer.CHANNEL_SDF))<.0001)
					if d<0.:
						for channel in [VoxelBuffer.CHANNEL_INDICES,VoxelBuffer.CHANNEL_WEIGHTS]:
							assert(source.get_voxel_v(v,channel)==adjacent.get_voxel_v(q,channel))
					samples += 1
	assert(samples>0)
	print("BOUNDARY ",plan.key," regenerated ",checks," seam ",samples)


func _claims(plan: Plan) -> void:
	var world := preload("../production/world.gd").new()
	world.use_plan(plan,"Probe")
	var recipes := preload("../island/recipes.gd")
	var locks := []
	locks.resize(38)
	locks.fill(false)
	var recipe := recipes.make(plan,"Profile",locks,plan.access.primary)
	assert(recipe.version==5 and recipes.valid(recipe))
	var distribution := preload("../art/rocks/distribution.gd")
	assert(distribution.address(Vector3(-.01,0,-8.01))==Vector2i(-1,-2))
	assert(distribution.address(Vector3(8.,0,-8.))==Vector2i(1,-1))
	var first := distribution.new(world)
	var reverse := distribution.new(world)
	var origin := distribution.address(plan.info.cliff)
	var ids := {}
	var cells: Array[Vector2i] = []
	var keys := {}
	for z in range(-5,6):
		for x in range(-5,6):
			var cell := origin+Vector2i(x,z)
			cells.append(cell)
			for c: Dictionary in first.candidates(cell):
				assert(distribution.address(Vector3(c.p.x,0,c.p.y))==cell)
				assert(not ids.has(c.id))
				if first.clear_of_neighbors(cell,c):
					ids[c.id] = c
					keys[c.key] = true
	cells.reverse()
	var others := {}
	for cell in cells:
		for c: Dictionary in reverse.candidates(cell):
			if reverse.clear_of_neighbors(cell,c):
				others[c.id] = c
	assert(others==ids and ids.size()>0)
	for a: Dictionary in ids.values():
		for b: Dictionary in ids.values():
			if a.id<b.id:
				assert(a.p.distance_to(b.p)>=.58*(a.length+b.length))
	assert(first.cache.size()<=225)
	print("CLAIMS ",plan.key," competing winners ",ids.size()," variants ",keys.size())
