extends Node

const Terrain = preload("../production/terrain.gd")
const World = Terrain.World
const Checkpoint = Terrain.Checkpoint
const CUT := Vector3(0,12,16)
const MOUND := Vector3(-8,13,16)
const CAVITY := Vector3(0,6,16)
const PAINT := Vector3(6,12,16)
@onready var game := get_parent()
@onready var player: CharacterBody3D = game.walker
var failures := 0
var terrain: Terrain
var world := World.new()
var graphical := DisplayServer.get_name()!="headless"


func check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func wait_ready() -> void:
	for i in 900:
		await frames(1)
		if not game.loading:
			return
	check(false,"Loading timeout")


func unit() -> void:
	var seeds := {}
	for system: String in World.SYSTEMS:
		var value := world.derive(system)
		check(value==World.new().derive(system) and value!=World.new(156).derive(system),"Seed mismatch")
		seeds[value] = true
	check(seeds.size()==World.SYSTEMS.size() and world.derive("tree",1)!=world.derive("tree",2),"Seed independence")
	check(World.cell(Vector3(-.01,-96,2047.9))==Vector3i(-1,-192,4095),"Negative floor")
	check(World.block(Vector3i(-17,16,-16))==Vector3i(-2,1,-1),"Data block")
	check(World.block(Vector3i(-32,31,32),32)==Vector3i(-1,0,1),"Mesh block")
	check(not World.contains(world.bounds,world.bounds.end) and World.contains(world.bounds,world.bounds.position),"Half-open bounds")
	var field := preload("../production/field.gd").new().build(world.derive("elevation"))
	var buffer := VoxelBuffer.new()
	buffer.create(16,16,16)
	var p := Vector3(240,16,256)
	field.generate_block(buffer,p,0)
	var a := buffer.get_channel_as_byte_array(VoxelBuffer.CHANNEL_SDF)
	field.generate_block(buffer,-p,0)
	field.generate_block(buffer,p,0)
	check(a==buffer.get_channel_as_byte_array(VoxelBuffer.CHANNEL_SDF),"Generation order")
	preload("../production/field.gd").new().build(World.new(156).derive("elevation")).generate_block(buffer,p,0)
	check(a!=buffer.get_channel_as_byte_array(VoxelBuffer.CHANNEL_SDF),"Seed variation")


func ray(p: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(p+Vector3.UP*5,p-Vector3.UP*5,1,[player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	return -1000 if hit.is_empty() else hit.position.y


func stroke(p: Vector3, add: bool) -> void:
	var start := Time.get_ticks_usec()
	check(terrain.editor.apply("add" if add else "dig",p,1.75,5),"Edit refused")
	for i in 120:
		await frames(1)
		var h := ray(p)
		if (h>14 if add else h>9 and h<11):
			print("EDIT ",p," add=",add," y=",h," cpu_us=",terrain.editor.cpu_us," collision_us=",Time.get_ticks_usec()-start)
			return
	check(false,"Stale collision "+str(ray(p)))


func verify_edits() -> void:
	var q := terrain.queries
	check(not q.point(CUT).solid and q.point(CUT,true).solid and q.point(CUT).modified,"Cut")
	check(q.point(MOUND).solid and q.point(MOUND).material==5,"Added sand "+str(q.point(MOUND)))
	check(not q.point(CAVITY).solid and q.point(CAVITY+Vector3.UP*2).solid,"Cavity and roof")
	check(q.point(PAINT).material==6 and q.point(PAINT).modified,"Paint "+str(q.point(PAINT)))
	check(ray(CUT)>9 and ray(CUT)<11 and ray(MOUND)>14,"Restored collision")


func exercise() -> void:
	var q := terrain.queries
	check(q.surface(Vector2.ZERO).vegetation and q.surface(Vector2.ZERO).normal==Vector3.UP,"Meadow")
	check(q.point(world.bounds.position).solid and not q.point(world.bounds.end-Vector3.ONE*.5).solid,"Extreme points")
	check(q.point(world.bounds.end).is_empty(),"Outside")
	check(not q.point(Vector3(16,6,0)).solid and q.point(Vector3(16,11,0)).solid,"Tunnel")
	check(not terrain.editor.apply("add",player.position,2),"Added inside player")
	var marker := Node3D.new()
	terrain.add_child(marker)
	marker.position = CUT
	terrain.editor.changed.connect(func(box: AABB) -> void:
		if is_instance_valid(marker) and box.has_point(marker.position) and not q.point(marker.position).solid:
			marker.queue_free(),CONNECT_ONE_SHOT)
	await stroke(CUT,false)
	await stroke(MOUND,true)
	await frames(8)
	check(not is_instance_valid(marker),"Unsupported object")
	check(terrain.editor.apply("dig",CAVITY,1),"Excavate")
	check(terrain.editor.apply("paint",PAINT,2,6),"Paint")
	await frames(12)
	check(terrain.editor.history() and q.point(PAINT).material==1,"Undo")
	await frames(8)
	check(terrain.editor.history(true),"Redo")
	await frames(8)
	var pad := Vector3(-8,13,4)
	check(terrain.editor.apply("level",pad,2),"Level")
	await frames(10)
	check(absf(ray(pad)-13)<.2,"Level height "+str(ray(pad)))
	check(terrain.editor.apply("smooth",pad,2),"Smooth")
	await frames(12)
	verify_edits()
	measure("edits")
	for i in 60:
		check(terrain.editor.apply("dig" if i%2==0 else "add",Vector3(-16,12,16),1.5,7),"Repeated edit")
		await frames(4)
	await frames(20)
	check(ray(Vector3(-16,12,16))>13,"Repeated collision")
	measure("")
	player.look(Vector2(88,-35))
	player.set_physics_process(false)
	var pose := [player.position,player.rotation,player.eyes.rotation]
	var file := FileAccess.open("user://expected",FileAccess.WRITE)
	file.store_var(pose)
	file.close()
	for i in 2:
		var start := Time.get_ticks_msec()
		check(await terrain.save(),"Save "+terrain.checkpoint.error)
		print("SAVE ms ",Time.get_ticks_msec()-start," bytes ",FileAccess.open(terrain.checkpoint.working,FileAccess.READ).get_length())
		player.set_physics_process(false)


func cleanup() -> void:
	var old: WeakRef = weakref(terrain)
	game.home()
	await frames(45)
	var stats := VoxelEngine.get_stats()
	print("CLEAN ",stats)
	check(old.get_ref()==null and stats.thread_pools.general.tasks==0 and stats.memory_pools.voxel_used==0,"Cleanup")


func _ready() -> void:
	var sandbox := OS.get_environment("ISLAND_TEST_HOME")
	if sandbox.is_empty() or sandbox!=OS.get_environment("XDG_DATA_HOME") or not OS.get_user_data_dir().begins_with(sandbox+"/"):
		push_error("Use ./production.sh test or graphics with disposable save data")
		get_tree().quit(2)
		return
	await get_tree().process_frame
	unit()
	var restore := "read" in OS.get_cmdline_user_args()
	var start := Time.get_ticks_msec()
	if not game.production(world,restore):
		push_error("Load refused")
		get_tree().quit(1)
		return
	terrain = game.lab
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await wait_ready()
	print("LOADED ",Time.get_ticks_msec()-start,terrain.counts())
	if restore:
		var expected: Array = FileAccess.open("user://expected",FileAccess.READ).get_var(false)
		var actual := [player.position,player.rotation,player.eyes.rotation]
		check(expected==actual,"Pose "+str(expected)+" vs "+str(actual))
		verify_edits()
		coarse_edit()
		transitions()
		controls_check()
		await travel()
		await movement()
	else:
		await frames(30)
		transitions()
		await exercise()
	await cleanup()
	if restore:
		await compare()
		validate_files()
	print("VERIFY PASS" if failures==0 else "VERIFY FAILED")
	get_tree().quit(0 if failures==0 else 1)


func travel() -> void:
	for index in [1,2,3,4,5,6,7,0]:
		var p: Vector3 = Terrain.LOCATIONS[index]
		var start := Time.get_ticks_msec()
		terrain.relocate(p)
		await wait_ready()
		await frames(10)
		print("TRAVEL ",index," ms=",Time.get_ticks_msec()-start," player=",player.position," counts=",terrain.counts())
		check(player.is_on_floor() and player.position.distance_to(p)<28,"Relocation "+str(index))
		if index==6:
			check(not terrain.brush.is_area_editable(AABB(CUT*2,Vector3.ONE)) and ray(CUT)<-999,"Eviction")
			check(terrain.queries.point(CUT).modified and terrain.queries.point(PAINT).material==6,"Remote edits")
		if index==1:
			measure("underground")
			Input.action_press("north")
			await frames(60)
			Input.action_release("north")
			measure("")
			check(player.position.z< -2 and player.position.y<5,"Tunnel traversal")
		if graphical:
			measure("view"+str(index))
			player.rotation.y = [-.2,0.,-PI*.5,.9,0.,0.,0.,0.][index]
			player.eyes.rotation.x = .48 if index==2 else (1.05 if index==4 else -.35)
			await frames(60)
			measure("")
			await RenderingServer.frame_post_draw
			check(get_viewport().get_texture().get_image().save_png("res://benchmarks/production-%d.png" % index)==OK,"Capture")
	verify_edits()
	measure("teleport")
	for i in 6:
		terrain.relocate(Terrain.LOCATIONS[6+i%2])
		await frames(3)
	terrain.relocate(Terrain.LOCATIONS[0])
	await wait_ready()
	await frames(30)
	verify_edits()
	measure("")


func movement() -> void:
	player.rotation = Vector3.ZERO
	var start := player.position
	measure("walk")
	Input.action_press("north")
	await frames(120)
	check(start.z-player.position.z>6 and player.is_on_floor(),"Walk across zero")
	measure("sprint")
	Input.action_press("sprint")
	await frames(480)
	check(start.z-player.position.z>50 and player.is_on_floor(),"Sprint across blocks")
	Input.action_release("north")
	measure("reversals")
	for i in 10:
		var action := "east" if i%2 else "west"
		Input.action_press(action)
		for j in 24:
			player.rotate_y(.15)
			await frames(1)
		Input.action_release(action)
	Input.action_release("sprint")
	check(player.is_on_floor(),"Direction changes")
	measure("")


func validate_files() -> void:
	var store := Checkpoint.new()
	check(store.open(world,world.identifier(),true),"Open save")
	var other := Checkpoint.new()
	check(not other.open(world,"another",true),"World isolation")
	var incompatible := World.new()
	incompatible.bounds.size.y += 16
	check(not other.open(incompatible,world.identifier(),false),"Reject config")
	var file := FileAccess.open(store.directory+"pending",FileAccess.WRITE)
	file.store_string("partial")
	file.close()
	var data := store.read_manifest()
	check(not data.is_empty(),"Interrupted manifest")
	var path := store.directory+"manifest"
	var bytes := FileAccess.get_file_as_bytes(path)
	for index in [0,2]:
		var bad := data.duplicate(true)
		if index==0:
			bad[0] = 999
		else:
			bad[2][2] = 999
		var payload := var_to_bytes(bad)
		file = FileAccess.open(path,FileAccess.WRITE)
		file.store_buffer(payload.hex_encode().sha256_text().to_ascii_buffer())
		file.store_buffer(payload)
		file.close()
		check(not other.open(world,world.identifier(),true) and other.error.begins_with("Incompatible"),"Unsupported version")
	file = FileAccess.open(path,FileAccess.WRITE)
	file.store_string("bad")
	file.close()
	check(not other.open(world,world.identifier(),true),"Manifest truncation")
	file = FileAccess.open(path,FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()
	file = FileAccess.open(store.directory+data[3],FileAccess.WRITE)
	file.store_string("bad")
	file.close()
	check(not other.open(world,world.identifier(),true),"Corrupt block store")


func microbench() -> void:
	var mesher := terrain.volume.mesher
	var pad := mesher.get_minimum_padding()
	var side := world.mesh_edge+pad+mesher.get_maximum_padding()
	var buffer := VoxelBuffer.new()
	buffer.create(side,side,side)
	var total := Vector3.ZERO
	for i in 21:
		var a := Time.get_ticks_usec()
		terrain.volume.generator.generate_block(buffer,Vector3(0,16,0)-Vector3.ONE*pad,0)
		var b := Time.get_ticks_usec()
		var mesh := mesher.build_mesh(buffer,[])
		var c := Time.get_ticks_usec()
		var shape := mesh.create_trimesh_shape()
		var d := Time.get_ticks_usec()
		check(shape!=null,"Collision microbench")
		if i>0:
			total += Vector3(b-a,c-b,d-c)
	print("MICRO ",world.mesh_edge," gen/mesh/shape us ",total/20)


func compare() -> void:
	for edge in [16,32]:
		world.mesh_edge = edge
		check(game.production(world),"Scene switch")
		terrain = game.lab
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		await wait_ready()
		await frames(15)
		microbench()
		await stroke(CUT,false)
		await frames(12)
		await stroke(MOUND,true)
		await frames(20)
		await cleanup()


var phase := ""
var intervals: Array[float] = []
var previous := 0


func measure(label: String) -> void:
	if not graphical:
		return
	if not intervals.is_empty():
		intervals.sort()
		var n := intervals.size()
		var total := 0.0
		for ms in intervals:
			total += ms
		print("PHASE %s n=%d fps=%.2f p50=%.2f p95=%.2f p99=%.2f max=%.2f" % [phase,n,n*1000/total,intervals[ceili(n*.5)-1],intervals[ceili(n*.95)-1],intervals[ceili(n*.99)-1],intervals[-1]])
	phase = label
	intervals.clear()
	previous = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	if not phase.is_empty():
		var now := Time.get_ticks_usec()
		intervals.append((now-previous)*.001)
		previous = now


func transitions() -> void:
	var active := 0
	var masks := 0
	for lod in terrain.volume.lod_count:
		var seen := false
		for x in range(-6,7):
			for z in range(-6,7):
				for y in range(-2,4):
					var info := terrain.volume.debug_get_mesh_block_info(Vector3(x,y,z),lod)
					if info.loaded and info.visual_active and info.meshed:
						seen = true
						if info.transition_mask!=0:
							masks += 1
						check(info.transition_mask==info.recomputed_transition_mask,"Stale transition")
		active += int(seen)
	# The debug collision flag tracks enablement even on blocks without a shape.
	var remote := Vector3(-110,terrain.queries.elevation(Vector2(-110,0)),0)
	check(ray(remote)<-999,"Distant physics shape")
	print("LOD active=",active," transitions=",masks)
	check(active==terrain.volume.lod_count and masks>0,"Missing LODs")


func coarse_edit() -> void:
	var data := VoxelBuffer.new()
	data.create(16,16,16)
	var code := terrain.volume.stream.load_voxel_block(data,Vector3i(0,0,1),1)
	check(code==VoxelStream.RESULT_BLOCK_FOUND and data.get_voxel_f(0,12,0,VoxelBuffer.CHANNEL_SDF)>0,"Coarse cut")


func controls_check() -> void:
	var event := InputEventKey.new()
	event.pressed = true
	for key in [KEY_F4,KEY_F7,KEY_F7,KEY_TAB,KEY_7,KEY_F4]:
		event.keycode = key
		game._input(event)
	check(game.developer.material==7 and game.developer.operation==1 and not game.developer.enabled and player.eyes.current,"Developer controls")
