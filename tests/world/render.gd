extends "run.gd"
## Isolated whole-frame deltas on a fixed camera. Shader mutations are
## confined to this disposable process and never saved.
var ocean: MeshInstance3D


func _visit(_cycle: int) -> bool:
	var sets := {158:["Near","Close","Meadow","Shore","Creek","Summit","Excavation","Overview"],
		845305:["Cliff","Rock"],845306:["Wetland","Beach"],845571:["Pond"]}
	var key: int = sets.keys()[_cycle] if cfg.case=="gallery" else 158
	var plan := Bedrock.new()
	assert(plan.generate(key))
	var world := World.new()
	world.use_plan(plan,"Render",plan.access.primary)
	assert(game.production(world))
	terrain = game.lab
	await settle()
	for child in terrain.get_children():
		if child is MeshInstance3D and child.mesh is PlaneMesh:
			ocean = child
	assert(ocean)
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	var views := preload("../../art/views.gd").new(terrain)
	# Same 51 cm ground camera as the Stage 4B "Near" plate.
	var eye: Vector3 = views.sites.Close[0]-Vector3.UP*1.17
	views.sites.Near = [eye,eye+Vector3(.24,-1.,-.52),eye]
	var art: RefCounted = game.developer.presentation
	var shader: Shader = art.ground.shader
	var original := shader.code
	var shadows: bool = terrain.sun.shadow_enabled
	var gallery: bool = cfg.case=="gallery"
	for site: String in (sets[key] if gallery else ["Close","Shore","Rock"]):
		views.place(site,cam,terrain)
		if site=="Overview":
			art.env.fog_density = .00005
		if site=="Excavation":
			var limit := Time.get_ticks_msec()+45000
			var idle := 0
			while idle<18:
				await get_tree().physics_frame
				if Time.get_ticks_msec()>limit:
					return false
				idle = idle+1 if not terrain.counts()[2] and terrain.can_move(views.excavation) else 0
			for depth: float in [.75,3.1,5.]:
				var deadline := Time.get_ticks_msec()+30000
				while not terrain.editor.apply("dig",views.excavation-Vector3.UP*depth,3.):
					if Time.get_ticks_msec()>deadline:
						return false
					await get_tree().physics_frame
				await settle()
		var start := Time.get_ticks_msec()
		var quiet := 0
		while quiet<16:
			await get_tree().process_frame
			if Time.get_ticks_msec()-start>45000:
				push_error("Render drain "+site)
				return false
			if terrain.counts()[2] or terrain.details.pending or terrain.details.todo or terrain.rocks.todo:
				quiet = 0
			else:
				quiet += 1
		if gallery:
			emit({"pose":str(cam.global_transform),"seed":key,"site":site,"fov":cam.fov})
			# ABBA on a single settled mesh set. Reconstruct the 4C.2 fetch.
			for variant: String in ["control","full","repeat","control_repeat"]:
				var code := original
				if variant.begins_with("control"):
					code = original.replace("return pigments[i];","return entry(i).rgb;")
				if shader.code!=code:
					shader.code = code
				await _sample(site,variant)
			shader.code = original
			continue
		for mode: String in ["full","debris","boulders","shadows","sea","fresh","sky","finish","textures","blend","flat","terrain","repeat"]:
			terrain.details.visible = mode!="debris"
			terrain.rocks.visible = mode!="boulders"
			terrain.sun.shadow_enabled = shadows and mode!="shadows"
			ocean.visible = mode!="sea"
			terrain.freshwater.visible = mode!="fresh"
			art.env.background_mode = Environment.BG_COLOR if mode=="sky" else Environment.BG_SKY
			terrain.volume.visible = mode!="terrain"
			var code := original
			match mode:
				"finish":
					code = code.replace("geo.x>=0.","false")
				"textures":
					code = code.replace("dist<32. &&","false &&")
				"blend":
					code = code.replace("probe==4?", "true?")
				"flat":
					code = code.left(code.find("void fragment()"))+"void fragment(){ALBEDO=tint;}"
			if shader.code!=code:
				shader.code = code
			await _sample(site,mode)
	if gallery:
		cam.top_level = false
		cam.near = .06
		cam.position = Vector3.UP*1.65
		game.home()
		for i in 120:
			await get_tree().process_frame
			if i>=15 and not VoxelEngine.get_stats().tasks.values().max():
				break
	return true


func _sample(site: String, mode: String) -> void:
	var start := Time.get_ticks_usec()
	for i in 32:
		await get_tree().process_frame
	var warm := Time.get_ticks_usec()-start
	if mode in ["full","control"] and cfg.capture:
		await RenderingServer.frame_post_draw
		assert(get_viewport().get_texture().get_image().save_png("res://benchmarks/world/"+output+"-"+mode+"-"+site+".png")==OK)
	var times: Array[float] = []
	start = Time.get_ticks_usec()
	var last := start
	for i in 160:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now-last)*.001)
		last = now
	times.sort()
	emit({"site":site,"omit":mode,"warm_ms":warm*.001,"rate":160e6/(last-start),"median":times[79],
		"p95":times[151],"draw":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
