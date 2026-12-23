extends "../coast/coast.gd"

const World = preload("world.gd")
const Materials = preload("materials.gd")
var config: World
var volume := VoxelLodTerrain.new()
var viewer := VoxelViewer.new()
var brush: VoxelTool
var spawn := Vector3(0,13,10)
var mode := 4


func setup(world: World, path: String) -> void:
	config = world
	var mesher := VoxelMesherTransvoxel.new()
	mesher.texturing_mode = VoxelMesherTransvoxel.TEXTURES_MIXEL4_S4
	mesher.mesh_optimization_enabled = world.facets>0
	mesher.mesh_optimization_target_ratio = 0.42
	mesher.mesh_optimization_error_threshold = 0.009
	volume.mesher = mesher
	volume.material = Materials.surface(world.facets)
	volume.mesh_block_size = world.mesh_edge
	volume.lod_count = maxi(3,ceili(log(world.distance)/log(2.0))-4)
	volume.lod_distance = world.band
	volume.secondary_lod_distance = 48
	volume.streaming_system = VoxelLodTerrain.STREAMING_SYSTEM_CLIPBOX
	volume.view_distance = world.distance*2
	volume.collision_lod_count = 1
	var align := world.mesh_edge << (volume.lod_count-1)
	var low := (world.bounds.position*2/align).floor()*align
	volume.voxel_bounds = AABB(low,(world.bounds.end*2/align).ceil()*align-low)
	volume.scale = Vector3.ONE*World.STEP
	var stream := VoxelStreamSQLite.new()
	stream.database_path = path
	volume.stream = stream
	volume.generator = preload("field.gd").new().build(world.derive("elevation"))
	brush = volume.get_voxel_tool()
	brush.channel = VoxelBuffer.CHANNEL_SDF
	viewer.view_distance = world.distance
	viewer.requires_collisions = true
	viewer.position = spawn
	add_child(volume)
	add_child(viewer)


func _ready() -> void:
	if not config:
		setup(World.new(),ProjectSettings.globalize_path("user://preview-%d.sqlite" % OS.get_process_id()))
	add_child(solids)
	add_child(detail)
	add_child(flowers)
	_lighting()
	_ocean(8400,true)
	sun.light_energy *= 0.46
	sun.shadow_bias = 0.15
	sun.shadow_normal_bias = 2.5
	var env := get_world_3d().environment
	env.sky.sky_material.ground_bottom_color = Color("bfd6d8")
	env.sky.sky_material.ground_horizon_color = Color("d3dedb")
	env.fog_density = 1.35/config.distance


func counts() -> Array:
	var info := VoxelEngine.get_stats()
	var jobs := 0
	for count: int in info.tasks.values():
		jobs += count
	return [volume.debug_get_mesh_block_count(),volume.debug_get_data_block_count(),jobs,info.memory_pools.voxel_used/1048576.0]


func metrics() -> String:
	return ("\nBrush %.2f ms    Ray change %d ms" % [editor.cpu_us*.001,collision_ms])+"\n%d mesh blocks   %d data   %d jobs   %.1f MiB pool" % counts()


const Queries = preload("queries.gd")
const Editor = preload("editor.gd")
const Checkpoint = preload("checkpoint.gd")
const LOCATIONS := [Vector3(0,13,10),Vector3(16,5,0),Vector3(39,18,0),
	Vector3(860,205,780),Vector3(-160,-39,42),Vector3(0,4,-94),
	Vector3(-1900,24,1900),Vector3(1900,-10,-1900)]
var queries: Queries
var editor: Editor
var checkpoint: Checkpoint
var player: CharacterBody3D
var message := ""
var location := 0
var quiet := 0
var target: Vector3
var last_move := -1000
var saving := false
var started := 0
var pending_pose: Array
var collision_ms := -1
var probe: PhysicsRayQueryParameters3D
var previous_hit: Vector3
var stroke_time: int


func initialize(world: World, walker: CharacterBody3D, store: Checkpoint) -> void:
	checkpoint = store
	setup(world,checkpoint.working)
	player = walker
	queries = Queries.new(volume,world.bounds)
	editor = Editor.new(volume,player,world.bounds)
	pending_pose = checkpoint.pose
	if not pending_pose.is_empty():
		spawn = pending_pose[0]


func relocate(destination: Vector3) -> void:
	if saving or not World.contains(config.bounds,destination):
		return
	quiet = 0
	started = Time.get_ticks_msec()
	get_parent().loading = true
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	player.velocity = Vector3.ZERO
	target = destination
	if Time.get_ticks_msec()-last_move>=150:
		_move_viewer()


func _move_viewer() -> void:
	last_move = Time.get_ticks_msec()
	player.position = target
	viewer.position = target


func ready_to_walk() -> bool:
	if target!=player.position:
		if Time.get_ticks_msec()-last_move>=150:
			_move_viewer()
		return false
	var p := player.position
	if counts()[2]>0 or not volume.is_area_meshed(AABB(p*2-Vector3.ONE*3,Vector3.ONE*7),0):
		quiet = 0
	else:
		quiet += 1
	if Time.get_ticks_msec()-started>15000:
		pending_pose = []
		message = "Relocation timed out. Recovering near the meadow."
		relocate(Vector3(0,queries.elevation(Vector2(0,10))+1,10))
		return false
	if quiet<6:
		return false
	var ray := PhysicsRayQueryParameters3D.create(p+Vector3.UP,p+Vector3.DOWN*28,1,[player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	var capsule := PhysicsShapeQueryParameters3D.new()
	capsule.shape = player.get_node("Body").shape
	capsule.collision_mask = 1
	capsule.exclude = [player.get_rid()]
	capsule.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*.95)
	var blocked := not get_world_3d().direct_space_state.intersect_shape(capsule,1).is_empty()
	if hit.is_empty() or blocked or queries.point(p+Vector3.UP).get("solid",true):
		if not pending_pose.is_empty():
			message = "Unsafe checkpoint. Moving to surface."
		pending_pose = []
		var height := queries.elevation(Vector2(p.x,p.z))
		if is_finite(height) and height+1<config.bounds.end.y and absf(height+1-p.y)>.05:
			relocate(Vector3(p.x,height+1,p.z))
		else:
			relocate(LOCATIONS[0])
		return false
	if pending_pose.is_empty():
		player.position.y = hit.position.y+.06
	else:
		player.position = pending_pose[0]
		player.rotation = pending_pose[1]
		player.eyes.rotation = pending_pose[2]
		pending_pose = []
	player.set_process_unhandled_input(true)
	return true


func can_move(p: Vector3) -> bool:
	return config.bounds.grow(-.5).has_point(p) and volume.is_area_meshed(AABB(p*2-Vector3.ONE*4,Vector3.ONE*9),0)


func save() -> bool:
	if saving or get_parent().loading:
		return false
	saving = true
	editor.locked = true
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	var pose := [player.position,player.rotation,player.eyes.rotation]
	var deadline := Time.get_ticks_msec()+15000
	var idle := 0
	while idle<6 and Time.get_ticks_msec()<deadline:
		await get_tree().physics_frame
		idle = idle+1 if counts()[2]==0 else 0
	var done := false
	if idle>=6:
		var tracker := volume.save_modified_blocks()
		while not tracker.is_complete() and Time.get_ticks_msec()<deadline:
			await get_tree().process_frame
		if tracker.is_complete() and not tracker.is_aborted():
			volume.stream.flush()
			done = checkpoint.commit(pose)
	saving = false
	editor.locked = false
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	message = "Checkpoint saved" if done else "Save failed. "+checkpoint.error
	return done


func _physics_process(_delta: float) -> void:
	if probe:
		var hit := get_world_3d().direct_space_state.intersect_ray(probe)
		var elapsed := Time.get_ticks_msec()-stroke_time
		if hit.is_empty() or previous_hit.distance_to(hit.position)>.02:
			collision_ms = elapsed
			probe = null
		elif elapsed>2000:
			collision_ms = -1
			probe = null
