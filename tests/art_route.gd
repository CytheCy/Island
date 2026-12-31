extends "island_route.gd"
const Presentation = preload("../art/presentation.gd")
var art: Presentation
const ROOT := "res://benchmarks/art/"


func _ready() -> void:
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	var mode := args[2]
	if mode!="native" and DisplayServer.get_name()=="X11":
		get_window().unresizable = true
		assert(game.resolution()==Vector2i(1600,900))
	var style := int(args[3])
	print("DISPLAY ",DisplayServer.get_name(),game.resolution()," sync ",DisplayServer.window_get_vsync_mode()," baseline ",memory())
	var plan := preload("../island/bedrock.gd").new() if OS.get_environment("ROCKS")=="1" else Island.new()
	assert(plan.generate(158))
	print("PLAN ",plan.plan_ms," ",plan.draw_ms," ",plan.timings)
	var world := World.new()
	world.use_plan(plan,"Art",plan.access.primary)
	game.options.set_value("game",game.STYLE_KEY,style)
	# Earlier art and material routes retain their original workload.
	if OS.get_environment("DETAIL_ROUTE")!="1":
		game.options.set_value("game","Ground details",false)
	var start := Time.get_ticks_usec()
	assert(game.production(world))
	terrain = game.lab
	print("BUILD ",terrain.preparation," total ",Time.get_ticks_usec()-start)
	art = game.developer.presentation
	assert(art.style==style)
	while not terrain.volume.debug_get_mesh_block_count():
		await get_tree().process_frame
	print("FIRST MESH us ",Time.get_ticks_usec()-start)
	await settle()
	print("LOAD ",Time.get_ticks_usec()-start," ",walker.position," ",memory())
	game.developer.set_process(false)
	game.controls.hud.hide()
	if mode=="sample":
		for i in 6:
			art.select(i)
			await snap("start-%d"%i)
		terrain.relocate(plan.views.Meadow)
		await settle()
		cam.rotation.x = -.48
		for i in 6:
			art.select(i)
			await snap("meadow-%d"%i)
	elif mode.is_valid_int():
		terrain.relocate(plan.route[0])
		await settle()
		art_benchmark = true
		if OS.get_environment("GROUND_ROUTE")=="1":
			assert(art.detailed() and art.quality()==1)
			var sites := preload("../art/views.gd").new(terrain)
			ground_stops = {"DrySlope":sites.sites.Dry[2],"Sand":Vector3(584,2.6,-432)}
			if OS.get_environment("DETAIL_ROUTE")=="1":
				ground_stops.Gravel = Vector3(96,2.6,1640)
				assert(terrain.details.enabled and terrain.details.quality==1)
			print("GROUND Medium ",ground_stops)
		if terrain.rocks and DisplayServer.get_name()=="headless":
			var exercise := preload("rock_route.gd").new(terrain,0.)
			var begin := Time.get_ticks_msec()
			while exercise.step((Time.get_ticks_msec()-begin)*.001):
				await get_tree().physics_frame
			assert(exercise.landed and exercise.ceiling and exercise.edit)
		else:
			await traverse(float(mode),plan)
	art = null
	game.home()
	for i in 90:
		await get_tree().process_frame
		if i>15 and not VoxelEngine.get_stats().memory_pools.voxel_used and not VoxelEngine.get_stats().tasks.values().max():
			break
	print("END ",memory(),VoxelEngine.get_stats())
	assert(VoxelEngine.get_stats().memory_pools.voxel_used==0 and VoxelEngine.get_stats().tasks.values().max()==0)
	get_tree().quit()


func snap(label: String) -> void:
	game.controls.hud.hide()
	for j in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	assert(img.save_png(ROOT+label+".png")==OK)
	print("IMAGE ",label," ",img.get_size())
