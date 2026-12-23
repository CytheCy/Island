extends "../coast/coast.gd"

const Field = preload("field.gd")
const COLORS := ["9cb857","82573b","b0764f","8c8785","f2cf91","a69c8c"]
var volume: VoxelNode
var viewer := VoxelViewer.new()
var brush: VoxelTool
var mode: int
var world_seed: int
var radius: int
var decorations: bool
var meshes := 0
var blocks := 0
var history: Array[Array] = []
var last_edit := 0
var collision_latency := "n/a"
var probe: PhysicsRayQueryParameters3D
var previous_hit: Vector3
var stroke_time: int
var spawn := Vector3(0,9,12)
var started := Time.get_ticks_msec()


func setup(style: int, key: int, distance: int, trees: bool) -> void:
	mode = style
	world_seed = key
	radius = distance
	decorations = trees
	var surface := ShaderMaterial.new()
	surface.shader = preload("ground.gdshader")
	surface.set_shader_parameter("cubes",mode==1)
	surface.set_shader_parameter("facets",mode==3)
	if mode == 1:
		_setup_blocks(surface)
	else:
		_setup_sdf(surface)
	volume.scale = Vector3.ONE*0.5
	volume.stream = VoxelStreamMemory.new()
	volume.generator = Field.new().build(key,mode==1)
	brush = volume.get_voxel_tool()
	brush.channel = VoxelBuffer.CHANNEL_TYPE if mode==1 else VoxelBuffer.CHANNEL_SDF
	viewer.view_distance = distance
	viewer.position = spawn
	viewer.requires_collisions = true
	add_child(volume)
	add_child(viewer)


func _setup_blocks(surface: ShaderMaterial) -> void:
	var terrain := VoxelTerrain.new()
	var library := VoxelBlockyLibrary.new()
	library.add_model(VoxelBlockyModelEmpty.new())
	for hex: String in COLORS:
		var model := VoxelBlockyModelCube.new()
		model.color = Color(hex)
		model.set_material_override(0,surface)
		library.add_model(model)
	library.bake()
	var mesher := VoxelMesherBlocky.new()
	mesher.library = library
	terrain.mesher = mesher
	terrain.mesh_block_size = 32
	terrain.max_view_distance = radius*2
	var extent := maxi(256,radius*2)
	terrain.bounds = AABB(Vector3(-extent,-64,-extent),Vector3(extent*2,192,extent*2))
	terrain.block_loaded.connect(func(_p: Vector3i) -> void: blocks += 1)
	terrain.block_unloaded.connect(func(_p: Vector3i) -> void: blocks -= 1)
	terrain.mesh_block_entered.connect(func(_p: Vector3i) -> void: meshes += 1)
	terrain.mesh_block_exited.connect(func(_p: Vector3i) -> void: meshes -= 1)
	volume = terrain


func _setup_sdf(surface: ShaderMaterial) -> void:
	var terrain := VoxelLodTerrain.new()
	var mesher := VoxelMesherTransvoxel.new()
	mesher.texturing_mode = VoxelMesherTransvoxel.TEXTURES_MIXEL4_S4
	if mode == 3:
		mesher.mesh_optimization_enabled = true
		mesher.mesh_optimization_target_ratio = 0.24
		mesher.mesh_optimization_error_threshold = 0.025
	terrain.mesher = mesher
	terrain.material = surface
	terrain.mesh_block_size = 32
	terrain.lod_count = maxi(3,ceili(log(radius)/log(2.0))-4)
	terrain.lod_distance = 64
	if "--octree" not in OS.get_cmdline_user_args():
		terrain.streaming_system = VoxelLodTerrain.STREAMING_SYSTEM_CLIPBOX
	terrain.view_distance = radius*2
	terrain.collision_lod_count = 1
	var extent := maxi(512,radius*2)
	terrain.voxel_bounds = AABB(Vector3(-extent,-extent/2,-extent),Vector3(extent*2,extent,extent*2))
	volume = terrain


func _ready() -> void:
	solids.collision_layer = 2
	add_child(solids)
	add_child(detail)
	add_child(flowers)
	_lighting()
	_ocean(1800,true)
	sun.light_energy *= 0.56
	var env := get_world_3d().environment
	env.sky.sky_material.ground_bottom_color = Color("b5cdd2")
	env.sky.sky_material.ground_horizon_color = Color("c2d6d9")
	env.fog_density = 0.005
	rng.seed = world_seed
	if decorations:
		_grove()


func _grove() -> void:
	var grove := Facets.new()
	var buffer := VoxelBuffer.new()
	buffer.create(1,128,1)
	for i in 280:
		var x := rng.randi_range(-150,150)
		var z := rng.randi_range(-70,140)
		if abs(x)<26 or (x>40 and x<90 and z<25):
			continue
		volume.generator.generate_block(buffer,Vector3(x,0,z),0)
		for y in range(124,5,-1):
			var solid := buffer.get_voxel(0,y,0,VoxelBuffer.CHANNEL_TYPE)>0 if mode==1 else buffer.get_voxel_f(0,y,0,VoxelBuffer.CHANNEL_SDF)<0
			if solid:
				if y<51:
					_tree(grove,Vector3(x,y,z)*0.5,rng.randf_range(5,14))
				break
	_show_mesh(grove.mesh())


func edit(center: Vector3, size: float, add: bool, material: int) -> bool:
	var origin := center*2
	var r := size*2
	if not brush.is_area_editable(AABB(origin-Vector3.ONE*(r+5),Vector3.ONE*(2*r+10))):
		return false
	var before := Time.get_ticks_usec()
	brush.mode = VoxelTool.MODE_ADD if add else VoxelTool.MODE_REMOVE
	if mode==1:
		brush.mode = VoxelTool.MODE_SET
		brush.value = material if add else 0
	brush.do_sphere(origin,r)
	if mode!=1 and add:
		brush.mode = VoxelTool.MODE_TEXTURE_PAINT
		brush.texture_index = material
		brush.texture_falloff = 1
		brush.do_sphere(origin,r+1)
	last_edit = Time.get_ticks_usec()-before
	history.append([center,size,add,material])
	return true


func watch_collision(query: PhysicsRayQueryParameters3D, hit: Vector3, start: int) -> void:
	probe = query
	previous_hit = hit
	stroke_time = start
	collision_latency = "pending"


func _physics_process(_delta: float) -> void:
	if not probe:
		return
	var hit := get_world_3d().direct_space_state.intersect_ray(probe)
	var elapsed := Time.get_ticks_usec()-stroke_time
	if hit.is_empty() or previous_hit.distance_to(hit.position)>0.02:
		collision_latency = "%.1f ms" % (elapsed*0.001)
		probe = null
	elif elapsed>2000000:
		collision_latency = "n/a"
		probe = null


func counts() -> Array:
	if volume is VoxelLodTerrain:
		meshes = volume.debug_get_mesh_block_count()
		blocks = volume.debug_get_data_block_count()
	var info := VoxelEngine.get_stats()
	var jobs := 0
	for count: int in info.tasks.values():
		jobs += count
	return [meshes,blocks,jobs,info.memory_pools.voxel_used/1048576.0]


func metrics() -> String:
	var values := counts()
	var lods: int = 1 if mode==1 else volume.lod_count
	var header := "\nSeed %d   0.5 m   %d m   %d LODs" % [world_seed,radius,lods]
	var loaded := "\n%d mesh blocks   %d data   %d jobs   %.1f MiB voxel pool" % values
	var cpu := "%.2f ms" % (last_edit/1000.0) if last_edit else "n/a"
	return header + loaded + "\nBrush CPU %s   hit change %s\nLive mesh / collision build times n/a" % [cpu,collision_latency]
