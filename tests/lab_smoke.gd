extends Node

const Field = preload("../lab/field.gd")
const Game = preload("../game/main.gd")
const REMOVE := Vector3(0,7,16)
const ADD := Vector3(-5,8,12)
const CAVITY := Vector3(0,2,16)
const AWAY := Vector3(110,9,105)
@onready var game: Game = get_parent()
@onready var player := game.walker
var failures := 0
var terrain: Node


func check(ok: bool, reason: String) -> void:
	if not ok:
		push_error(reason)
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func sample(key: int, point: Vector3) -> float:
	var data := VoxelBuffer.new()
	data.create(1,1,1)
	Field.new().build(key,false).generate_block(data,point*2,0)
	return data.get_voxel_f(0,0,0,VoxelBuffer.CHANNEL_SDF)


func geography() -> void:
	var point := Vector3(-3,7,15)
	var first := sample(155,point)
	check(first==sample(155,point),"Seed mismatch")
	check(first!=sample(156,point),"Missing seed variation")
	check(sample(155,Vector3(32,6,-16))>0 and sample(155,Vector3(32,12,-16))<0,"Gallery or roof missing")
	check(sample(155,Vector3(32,-8,-16))<0,"Missing underground")


func compression() -> void:
	for cubes: bool in [true,false]:
		var generator := Field.new().build(155,cubes)
		var channel := VoxelBuffer.CHANNEL_TYPE if cubes else VoxelBuffer.CHANNEL_SDF
		for y in [-48,96]:
			var data := VoxelBuffer.new()
			data.create(16,16,16)
			generator.generate_block(data,Vector3(0,y,0),0)
			var before := data.get_channel_compression(channel)
			data.compress_uniform_channels()
			print("UNIFORM cube=",cubes," y=",y," native=",before," compressed=",data.get_channel_compression(channel))
			check(data.get_channel_compression(channel)==VoxelBuffer.COMPRESSION_UNIFORM,"Uniform volume")


func solid(p: Vector3) -> bool:
	var cell := Vector3i((p*2).floor())
	var brush: VoxelTool = terrain.brush
	if terrain.mode==1:
		return brush.get_voxel(cell)!=0
	return brush.get_voxel_f(cell)<0


func height(p: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(p+Vector3.UP*8,p+Vector3.DOWN*8,1,[player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	return -100.0 if hit.is_empty() else hit.position.y


func wait_ready() -> void:
	for i in 600:
		if not game.loading and player.is_on_floor() and player.position.y<8:
			return
		await frames(1)
	check(false,"No floor contact")


func verify(phase: String) -> void:
	# Sample only after collision updates propagate to both neighboring chunks.
	var start := Time.get_ticks_msec()
	for i in 180:
		if height(REMOVE)>3 and height(REMOVE)<6 and height(ADD)>8:
			break
		await frames(1)
	print("VERIFY ",terrain.mode," ",phase," extra_ms=",Time.get_ticks_msec()-start," heights=",height(REMOVE)," ",height(ADD))
	check(not solid(REMOVE) and not solid(CAVITY),"Excavation lost")
	check(solid(ADD),"Added material lost")
	check(height(REMOVE)>3 and height(REMOVE)<6,"Excavation collision at %f" % height(REMOVE))
	check(height(ADD)>8,"Addition collision missing")


func stroke(p: Vector3, add: bool) -> void:
	var start := Time.get_ticks_usec()
	check(terrain.edit(p,1.75,add,5),"Refused brush")
	for i in 300:
		await frames(1)
		var h := height(p)
		if (h>8 if add else h>3 and h<6):
			print("BRUSH ",terrain.mode," add=",add," cpu_us=",terrain.last_edit," collision_us=",Time.get_ticks_usec()-start)
			return
	check(false,"Collision did not change")


func stream() -> void:
	var bounds := AABB(REMOVE*2-Vector3.ONE,Vector3.ONE*2)
	player.set_physics_process(false)
	terrain.viewer.position = AWAY
	for i in 600:
		await frames(1)
		if not terrain.brush.is_area_editable(bounds) and height(REMOVE)<-50:
			break
	check(not terrain.brush.is_area_editable(bounds) and height(REMOVE)<-50,"Chunk did not unload")
	check(await game.controls.wait_for_stream(terrain),"Eviction did not settle")
	print("EVICT ",terrain.counts())
	terrain.viewer.position = player.position
	check(await game.controls.wait_for_stream(terrain),"Reload did not settle")
	for i in 600:
		await frames(1)
		if terrain.brush.is_area_editable(bounds) and height(REMOVE)>3 and height(REMOVE)<6 and height(ADD)>8:
			break
	print("RETURN ",terrain.counts())
	await verify("stream")
	player.set_physics_process(true)


func microbench() -> void:
	var volume: VoxelNode = terrain.volume
	var mesher := volume.mesher
	var pad := mesher.get_minimum_padding()
	var side := 32+pad+mesher.get_maximum_padding()
	var buffer := VoxelBuffer.new()
	buffer.create(side,side,side)
	var total := Vector3.ZERO
	for i in 21:
		var a := Time.get_ticks_usec()
		volume.generator.generate_block(buffer,Vector3.ONE*(-pad),0)
		var b := Time.get_ticks_usec()
		var mesh := mesher.build_mesh(buffer,[])
		var c := Time.get_ticks_usec()
		var shape := mesh.create_trimesh_shape()
		var d := Time.get_ticks_usec()
		check(shape!=null,"Failed collision build")
		if i>0:
			total += Vector3(b-a,c-b,d-c)
	print("CHUNK ",terrain.mode," mean us gen/mesh/shape ",total/20)


func controls_check() -> void:
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_F6
	game._input(key)
	check(game.controls.survey.current and not player.is_physics_processing(),"View mode")
	check(await game.controls.wait_for_stream(terrain),"View did not settle")
	key.keycode = KEY_F7
	game._input(key)
	await wait_ready()
	check(player.eyes.current,"Walker camera")
	player.eyes.rotation.x = -0.96
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	key.keycode = KEY_F4
	game._input(key)
	var count: int = terrain.history.size()
	game._input(click)
	await frames(40)
	check(terrain.history.size()==count+1 and terrain.collision_latency.ends_with("ms"),"Targeting or hit update")
	key.keycode = KEY_R
	game._input(key)
	check(game.panel.visible and get_tree().paused,"Missing confirmation")
	game.pages.get_child(2).pressed.emit()
	check(not game.panel.visible and terrain.history.size()==count+1,"Cancel reset")
	game._input(key)
	game.pages.get_child(1).pressed.emit()
	terrain = game.lab
	await wait_ready()
	check(terrain.history.is_empty(),"Reset brush history")


func exercise(style: int) -> void:
	game.menu()
	game.controls.menu()
	game.launch(style,155,64,false)
	terrain = game.lab
	await wait_ready()
	check(terrain.volume.get_data_block_size()==16 and terrain.volume.mesh_block_size==32,"Block dimensions")
	check(player.position.y>6 and player.position.y<8,"Spawn")
	check(terrain.volume.to_local(Vector3(-0.1,0,-16.1)).floor()==Vector3(-1,0,-33),"Coordinate conversion")
	check(solid(CAVITY) and not solid(ADD),"Initial samples")
	var initial := height(REMOVE)
	check(initial>6 and initial<8,"Initial ground")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	game._input(click)
	check(terrain.history.is_empty(),"Disabled edit")
	var key := InputEventKey.new()
	key.keycode = KEY_F4
	key.pressed = true
	game._input(key)
	check(game.controls.enabled,"F4")
	game.menu()
	game._input(click)
	check(terrain.history.is_empty(),"Paused edit")
	game.play()
	await stroke(REMOVE,false)
	await stroke(ADD,true)
	check(terrain.edit(CAVITY,1.0,false,4),"No excavation")
	check(solid(Vector3(0,3.5,16)),"Destroyed cavity roof")
	await frames(15)
	await verify("edit")
	player.look(Vector2(80,-40))
	var pose := player.position
	var yaw := player.rotation.y
	var pitch := player.eyes.rotation.x
	game.controls.save()
	for i in (5 if "--stress" in OS.get_cmdline_user_args() else 1):
		await stream()
	microbench()
	game.launch(style,155,64,false)
	terrain = game.lab
	await wait_ready()
	check(is_equal_approx(height(REMOVE),initial) and solid(CAVITY) and not solid(ADD),"Reset failed")
	game.controls.restore()
	terrain = game.lab
	await wait_ready()
	await frames(15)
	await verify("replay")
	print("POSE ",pose," ",player.position," ",yaw," ",player.rotation.y," ",pitch," ",player.eyes.rotation.x)
	check(player.position.distance_to(pose)<0.05 and is_equal_approx(player.rotation.y,yaw) and is_equal_approx(player.eyes.rotation.x,pitch),"Pose lost")
	await controls_check()
	var old: WeakRef = weakref(terrain)
	game.home()
	await frames(30)
	check(old.get_ref()==null and game.coast.is_inside_tree(),"Scene leak")
	game.play()
	await frames(35)
	check(player.is_on_floor(),"Cedar Cove floor")
	var info := VoxelEngine.get_stats()
	print("CLEANUP ",style," ",info)
	check(info.thread_pools.general.tasks==0 and info.memory_pools.voxel_used==0,"Outstanding work")


func _ready() -> void:
	await get_tree().process_frame
	print("DISPLAY ",DisplayServer.get_name()," ",game.resolution())
	geography()
	compression()
	for style in [1,2,3]:
		await exercise(style)
	print("LAB PASS" if failures==0 else "LAB FAILED")
	get_tree().quit(0 if failures==0 else 1)
