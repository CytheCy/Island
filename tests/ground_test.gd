extends "art_route.gd"
## Separate processes, disposable world. The camera sees a cut across a
## negative 16 m mesh boundary, a clay paint and a compacted gravel fill.
const Surfaces = preload("../art/ground/surfaces.gd")
const Presets = preload("../art/presets.gd")
const Views = preload("../art/views.gd")
const Grid = preload("../island/water_grid.gd")
const FIXTURE := "user://ground-test.dat"
const PATH := "res://benchmarks/ground/"
var graphics := DisplayServer.get_name()!="headless"


func _ready() -> void:
	await get_tree().process_frame
	var detail_test := OS.get_environment("DETAIL_TEST")=="1"
	game.options.set_value("game","Ground details",detail_test)
	var read := OS.get_cmdline_user_args()[2]=="ground_read"
	var plan := Island.new()
	assert(plan.generate(158))
	var world := World.new()
	var record: Array = []
	if read:
		record = FileAccess.open(FIXTURE,FileAccess.READ).get_var()
	world.use_plan(plan,"Ground",plan.access.primary,record[0] if read else "")
	var before := [plan.heights.to_byte_array(),plan.grade.to_byte_array(),plan.moisture.duplicate(),var_to_bytes(world.metadata())]
	assert(game.production(world,read))
	terrain = game.lab
	var checks := preload("detail_checks.gd").new(terrain)
	await settle()
	game.developer.open_art()
	art = game.developer.presentation
	assert(art.detailed() and art.surfaces.complete)
	print("GROUND TEST ",read," ",DisplayServer.get_name()," ",game.resolution())
	_resources(plan)
	if not read:
		await _panel()
		if detail_test:
			await checks.exercise(game.developer.art_lab)
		# Center the streamer on the bed without teleporting the walker into
		# deep water and triggering the shore recovery.
		walker.set_physics_process(false)
		var site: Vector3 = plan.views.Pond
		var point := Vector2(site.x,site.z)
		site.y = terrain.queries.elevation(point)-.3
		terrain.viewer.position = site
		var key := Grid.key(point)
		assert(art.surfaces.support.get_pixel(key%2048,key>>11).r==1.)
		for j in 40:
			await get_tree().physics_frame
		while terrain.counts()[2] or terrain.editor.settling:
			await get_tree().physics_frame
		assert(terrain.editor.apply("dig",site,2.))
		assert(not terrain.freshwater.sample(point).body_id and plan.query(point).body_id)
		assert(art.surfaces.support.get_pixel(key%2048,key>>11).r==0.)
		await settle()
		terrain.relocate(plan.views.Meadow)
		await settle()
	var center := Vector3(-320,0,-144)
	center.y = terrain.queries.elevation(Vector2(center.x,center.z),true)-.35
	var paint := center+Vector3(2.6,0.,1.)
	var mound := center-Vector3.RIGHT*3.4
	if not read:
		for op: String in ["add","smooth","level"]:
			assert(terrain.editor.apply(op,mound,1.5,6))
			await settle()
		assert(terrain.editor.apply("paint",paint,1.5,4))
		await settle()
		assert(terrain.editor.apply("dig",center,2.4))
		await settle()
	var current: Array = []
	for pos: Vector3 in [center,paint,mound,center-Vector3.UP*3,center-Vector3.UP*9]:
		current.append(terrain.queries.point(pos))
	assert(not current[0].solid and current[1].material==4 and current[4].material>=7)
	var decorations := {}
	if detail_test:
		await checks.drain()
		decorations = checks.snapshot(center)
		assert(not decorations.is_empty())
		print("DETAIL FIXTURE ",decorations.size())
	if read:
		if detail_test:
			assert(decorations==record[3])
		assert(record[1]==current)
		assert(record[2]==art.surfaces.support.get_data())
	else:
		assert(await terrain.save())
		var f := FileAccess.open(FIXTURE,FileAccess.WRITE)
		f.store_var([world.uid,current,art.surfaces.support.get_data(),decorations])
		f.close()
	var probe: Dictionary = terrain.queries.point(paint)
	_lods(center)
	if graphics:
		await _render(center,read)
	assert(terrain.queries.point(paint)==probe)
	assert(before==[plan.heights.to_byte_array(),plan.grade.to_byte_array(),plan.moisture.duplicate(),var_to_bytes(world.metadata())])
	var weak: WeakRef = weakref(art.surfaces.material.get_shader_parameter("marks"))
	var released: WeakRef
	if detail_test:
		released = weakref(terrain.details.batches.buckets.values()[0].mm)
	art = null
	game.home()
	for i in 240:
		await get_tree().process_frame
		if i>20 and not VoxelEngine.get_stats().tasks.values().max():
			break
	if detail_test:
		assert(not released.get_ref())
	assert(not weak.get_ref() and not VoxelEngine.get_stats().memory_pools.voxel_used)
	assert(not VoxelEngine.get_stats().tasks.values().max())
	print("END GROUND PASS ",read)
	get_tree().quit()


func _resources(plan: Island) -> void:
	assert(Surfaces.mask("absent")==null)
	for key: String in ["marks","shingle","duff","wash"]:
		var layer: Texture2D = art.ground.get_shader_parameter(key)
		assert(layer and layer.get_width()==(512 if key=="wash" else 1024))
	var p := Vector2(-320,-144)
	var field := art.surfaces.region
	var env := Surfaces.sample(field,p)
	var i := Plan.index(p)
	assert(is_equal_approx(env.r,plan.moisture[i]/255.))
	assert(is_equal_approx(env.g,plan.exposure[i]/255.))
	assert(is_equal_approx(env.b,plan.district[i]/255.))
	assert(absf(Surfaces.sample(field,p+Vector2(4,0)).r-(plan.moisture[i]+plan.moisture[i+1])/510.)<.0001)
	for axis: Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
		assert(absf(Surfaces.sample(field,p-axis*.001).r-Surfaces.sample(field,p+axis*.001).r)<.001)
	for id in range(1,10):
		var name := Surfaces.classify(id,1.,20.,env,.46,0.,false)
		assert(name!="Air" and name==Surfaces.classify(id,1.,20.,env,.46,0.,false))
	assert(Surfaces.classify(1,0.,20.,env,.46,0.,false)=="Exposed earth")
	for q in 3:
		game.options.set_value("game","Quality",q)
		game.apply()
		assert(art.quality()==q and art.table.get_pixel(16,0).r==q)
	game.options.set_value("game","Quality",1)
	game.apply()
	var old := art.values.duplicate()
	for key: String in art.Styles.GROUND:
		old.erase(key)
	assert(Presets.valid({"name":"Earlier","format":1,"style":5,"values":old}))
	art.select(5,old)
	assert(art.values==art.Styles.defaults(5))
	art.surfaces.complete = false
	art.apply()
	assert(art.ground==art.classic)
	art.surfaces.complete = true
	art.apply()


func _panel() -> void:
	var lab: CanvasLayer = game.developer.art_lab
	lab.choose(5)
	lab._baseline(true)
	assert(art.ground==art.classic)
	lab._baseline(false)
	lab._adjust(.3,"Transition width")
	assert(is_equal_approx(art.table.get_pixel(16,0).a,.3))
	lab.choose(5)
	assert(is_equal_approx(art.table.get_pixel(16,0).a,.65))
	cam.rotation.x = -1.1
	lab.identify()
	assert("LOD 0" in lab.probe.text)
	print("PROBE ",lab.probe.text)
	lab.toggle_panel()
	lab.inspect_samples(2)
	assert(lab.bench.mode==2 and lab.camera.current)
	if graphics:
		await snap("../ground/panel-"+DisplayServer.get_name())
	lab.toggle_panel()
	lab.navigate(1)
	assert(lab.bench.mode==3)
	lab.walk()
	await settle()
	assert(lab.bench==null and cam.current)


func _lods(center: Vector3) -> void:
	var transitions := 0
	var levels := 0
	for lod in terrain.volume.lod_count:
		var origin: Vector3 = (center/(16.*(1<<lod))).floor()
		var active := false
		for z in range(-5,6):
			for x in range(-5,6):
				for y in range(-2,3):
					var block: Dictionary = terrain.volume.debug_get_mesh_block_info(origin+Vector3(x,y,z),lod)
					if block.loaded and block.meshed and block.visual_active:
						assert(block.transition_mask==block.recomputed_transition_mask)
						transitions += int(block.transition_mask!=0)
						active = true
		levels += int(active)
	print("LEVELS ",levels," TRANSITIONS ",transitions)
	assert(levels==terrain.volume.lod_count and transitions>0)


func _render(center: Vector3, read: bool) -> void:
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	cam.global_position = center+Vector3(0,4.,3.4)
	cam.look_at(center)
	var label := "restore" if read else "write"
	await snap("../ground/"+label)
	var img := get_viewport().get_texture().get_image()
	if read:
		var initial := Image.load_from_file(PATH+"write.png")
		assert(initial.get_size()==img.get_size())
		var delta := 0.
		var count := 0
		for x in range(8,img.get_width()-8,8):
			for y in range(8,img.get_height()-8,8):
				var pixel := img.get_pixel(x,y)-initial.get_pixel(x,y)
				delta += absf(pixel.r)+absf(pixel.g)+absf(pixel.b)
				count += 3
		print("RESTORE mean absolute levels ",255.*delta/count)
		assert(delta/count<.01)
	else:
		game.developer.art_lab._adjust(0.,"Transition width")
		await snap("../ground/narrow")
		var changed := get_viewport().get_texture().get_image()
		assert(img.get_data()!=changed.get_data())
	cam.top_level = false
