extends Node

const World = preload("../production/world.gd")
const Island = preload("../island/character.gd")
const Recipes = preload("../island/recipes.gd")
const Hydro = preload("../island/hydrology.gd")
const Plan = preload("../island/plan.gd")
@onready var game := get_parent()
@onready var walker: CharacterBody3D = game.walker
@onready var cam: Camera3D = walker.eyes
var art_benchmark := false
var ground_stops := {}
var frames: Array[float] = []
var jobs := 0
var travel := 0.
var terrain: Node


func memory() -> Vector2i:
	var file := FileAccess.open("/proc/self/status",FileAccess.READ)
	var result := Vector2i.ZERO
	while not file.eof_reached():
		var line := file.get_line()
		if line.begins_with("VmRSS:"):
			result.x = line.to_int()
		if line.begins_with("VmHWM:"):
			result.y = line.to_int()
	return result


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[args.find("--island")+1]
	if mode=="meadow":
		await get_tree().process_frame
		await meadow()
		print("END meadow")
		return
	await get_tree().process_frame
	print("DISPLAY ",DisplayServer.get_name(),game.resolution()," sync ",DisplayServer.window_get_vsync_mode()," baseline ",memory())
	if mode in ["write","read"]:
		await restart(mode=="read")
	var repeats := {"corridors":4,"inspect":12,"repeat":20,"ascent":8,"read":0,"write":0,"water":8,"rocks":8,"cuts":8,"outcrops":8,"gallery":6,"hike":3}
	repeats["overviews"] = 12
	for j in int(repeats.get(mode,1)):
		var plan: Plan = Plan.new() if OS.get_environment("ISLAND_LEGACY")=="1" and mode not in ["verify","rocks","cuts","outcrops","hike"] else preload("../island/geology.gd").new()
		if mode in ["verify","water","banks","cost","water-hike"] or ((mode.is_valid_int() or mode=="travel") and not OS.get_environment("ISLAND_LEGACY")):
			plan = preload("../island/hydrology.gd").new()
		if mode in ["corridors","verify","inspect","overviews","repeat","ascent","character-cost","character-travel"] or (mode.is_valid_int() and not OS.get_environment("ISLAND_LEGACY")):
			plan = Island.new()
		var seed_value := 158 if mode in ["banks","cost","water-hike"] or (mode.is_valid_int() and plan is Hydro) else 155+j
		if mode=="corridors":
			seed_value = [155,158,845530,845643][j]
			var requested := OS.get_environment("ISLAND_CORRIDOR_SEED")
			if requested and seed_value!=requested.to_int():
				continue
		if mode in ["inspect","overviews"]:
			if j<OS.get_environment("ISLAND_INSPECT_FROM").to_int():
				continue
			seed_value = [155,157,158,160,162,845301,845302,845303,845304,845305,845306,845307][j]
		assert(plan.generate(seed_value))
		var world := World.new()
		world.use_plan(plan,"Test %d"%j)
		if mode in ["overview","rocks","inspect","overviews"]:
			world.distance = 2048
		print("PLAN ",world.key," ms ",plan.plan_ms," chart ",plan.draw_ms," site ",plan.sites[0])
		var start := Time.get_ticks_msec()
		assert(game.production(world))
		print("INTEGRATION ms ",Time.get_ticks_msec()-start," static ",OS.get_static_memory_usage())
		terrain = game.lab
		await settle()
		print("LOAD ",Time.get_ticks_msec()-start,walker.position,terrain.counts(),memory())
		assert(walker.is_on_floor() and walker.position.y>0)
		if mode=="corridors":
			await corridor(plan)
		elif mode=="inspect":
			await inspect(plan)
		elif mode=="repeat":
			assert(await terrain.save())
			var before := Time.get_ticks_msec()
			assert(game.production(world,true))
			terrain = game.lab
			await settle()
			print("SWITCH ",j," restore ",Time.get_ticks_msec()-before," RSS ",memory()," static ",OS.get_static_memory_usage())
		elif mode=="support":
			terrain.relocate(plan.route[0])
			await settle()
			await traverse(1800.,plan,true)
		elif mode=="banks":
			await bank_test(plan)
		elif mode in ["cost","character-cost"]:
			await cost(plan)
		elif mode=="water":
			await water_gallery(plan)
		elif mode in ["overview","overviews"]:
			await overview()
			if mode=="overviews":
				cam.top_level = false
				cam.position = Vector3.UP*1.65
				cam.rotation = Vector3.ZERO
				cam.near = .06
		elif mode in ["hike","water-hike","ascent"]:
			await hike(plan)
		elif mode in ["travel","character-travel"]:
			await travel_test(plan)
		elif mode=="outcrops":
			await outcrop(plan)
		elif mode in ["rocks","cuts"]:
			await rocks(plan,mode=="cuts")
		elif mode=="gallery":
			await gallery(plan)
		elif mode=="verify":
			await verify(world)
		else:
			if plan.version>=2 and plan.route and (mode=="climb" or int(mode)>=150):
				terrain.relocate(plan.route[0])
				await settle()
			await traverse(340. if mode=="climb" else float(mode),plan)
		game.home()
		for i in 30:
			await get_tree().process_frame
	for i in 240:
		var stats := VoxelEngine.get_stats()
		if stats.memory_pools.voxel_used==0 and stats.tasks.values().max()==0:
			break
		await get_tree().process_frame
	print("END ",memory(),VoxelEngine.get_stats())
	assert(VoxelEngine.get_stats().memory_pools.voxel_used==0 and VoxelEngine.get_stats().tasks.values().max()==0)
	get_tree().quit()


func settle() -> void:
	var start := Time.get_ticks_msec()
	while game.loading:
		if game.lab.recovery_needed or Time.get_ticks_msec()-start>32000:
			push_error("Landing stopped at %s: %s %s %s"%[game.lab.target,game.lab.message,game.lab.landing_trace,VoxelEngine.get_stats()])
			get_tree().quit(1)
			return
		await get_tree().physics_frame
	for i in 14:
		await get_tree().physics_frame


func capture(label: String) -> void:
	if is_instance_valid(terrain) and terrain.config.plan and not walker.is_physics_processing():
		game.controls.hud.hide()
	for i in 45:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var file := "res://benchmarks/isle-%d-%s.jpg"%[terrain.config.key if is_instance_valid(terrain) else 155,label]
	get_viewport().get_texture().get_image().save_jpg(file,.93)


func gallery(plan: Plan) -> void:
	print("GALLERY ",plan.key," ",plan.info.area," ",plan.info.width," ",plan.info.length)
	plan.chart.save_png("res://benchmarks/isle-%d-map.png"%plan.key)
	game.stats.hide()
	game.developer.set_process(false)
	game.controls.hud.hide()
	await capture("shore")
	walker.set_physics_process(false)
	cam.top_level = true
	var origin := walker.position
	var cliff: Vector3 = plan.info.cliff
	var direction := Vector3.ZERO
	for j in 24:
		var a := Vector3.FORWARD.rotated(Vector3.UP,j*PI/12)
		if plan.query(Vector2(cliff.x+a.x*55,cliff.z+a.z*55)).get("ocean",false):
			direction = a
			break
	for shot in [["bay",origin+Vector3.UP*95,Vector3(plan.harbors[0].water.x,0,plan.harbors[0].water.y)],
			["cliff",cliff+direction*80+Vector3.DOWN*16,cliff-Vector3.UP*14],
			["inland",plan.info.summit+Vector3.UP*6,Vector3.ZERO],
			["overview",origin+Vector3.UP*440,origin+Vector3.FORWARD*155]]:
		cam.position = shot[1]
		cam.look_at(shot[2])
		terrain.viewer.position = cam.position
		for i in 30:
			await get_tree().physics_frame
		while terrain.counts()[2]:
			await get_tree().physics_frame
		await capture(shot[0])
	cam.top_level = false
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO


func overview() -> void:
	# Keep the viewer in the middle of the terrain. Raise only the camera.
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	cam.far = 6200
	cam.near = 50
	cam.position = Vector3(0,2650,750)
	if terrain.config.plan.version>=4:
		# Leave room for the near edge of the entire 4,096 m square.
		cam.position = Vector3(0,3360,460)
		cam.fov = 72.
	cam.look_at(Vector3.ZERO)
	cam.get_world_3d().environment.fog_density = .00005
	for node in terrain.get_children():
		if node is MeshInstance3D and node.mesh is PlaneMesh:
			node.mesh.size = Vector2(16000,16000)
			node.mesh.material.set_shader_parameter("horizon",10000.)
	terrain.viewer.position = Vector3.ZERO
	for j in 60:
		await get_tree().physics_frame
	while terrain.counts()[2]:
		await get_tree().physics_frame
	await capture("whole")


func verify(world: World) -> void:
	var plan: Plan = world.plan
	var position := walker.position
	assert(plan.query(Vector2(position.x,position.z)).component==1)
	var q = terrain.queries
	assert(absf(q.elevation(Vector2(position.x,position.z),true)-position.y)<.1)
	var center := position+Vector3.RIGHT*5
	center.y = q.elevation(Vector2(center.x,center.z))-.35
	assert(q.point(center).solid)
	var start := Time.get_ticks_usec()
	assert(terrain.editor.apply("dig",center,1.75))
	var ray := PhysicsRayQueryParameters3D.create(center+Vector3.UP*4,center-Vector3.UP*5,1,[walker.get_rid()])
	for i in 120:
		await get_tree().physics_frame
		var hit := walker.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit and hit.position.y<center.y-1.:
			break
	assert(walker.get_world_3d().direct_space_state.intersect_ray(ray).position.y<center.y-1.)
	print("DIG cpu_us ",terrain.editor.cpu_us," collision_us ",Time.get_ticks_usec()-start)
	var paint := position-Vector3.RIGHT*5
	paint.y = q.elevation(Vector2(paint.x,paint.z))-.4
	assert(terrain.editor.apply("paint",paint,1.5,8))
	await settle()
	assert(q.point(paint).material==8 and not q.point(center).solid)
	walker.rotation.y = .56
	cam.rotation.x = -.25
	var pose := [walker.position,walker.rotation,cam.rotation]
	start = Time.get_ticks_msec()
	assert(await terrain.save())
	print("SAVE ",Time.get_ticks_msec()-start)
	var other := World.new()
	var variant: Plan = plan
	if plan.version>=2:
		var geo := Island.new()
		geo.geo_seed = -44
		assert(geo.generate(plan.key))
		assert(geo.land==plan.land and geo.heights!=plan.heights)
		variant = geo
	other.use_plan(variant,"Same seed")
	assert(other.uid!=world.uid and game.production(other))
	await settle()
	assert(game.lab.queries.point(center).solid and game.lab.queries.point(paint).material!=8)
	assert(await game.lab.save())
	var wet := Island.new()
	wet.hydro_seed = 158
	assert(wet.generate(plan.key))
	assert(wet.land==plan.land and wet.mountain==plan.mountain and wet.water.quads!=plan.water.quads)
	var river := World.new()
	river.use_plan(wet,"Other water")
	assert(river.uid!=world.uid and river.uid!=other.uid and game.production(river))
	await settle()
	assert(game.lab.queries.point(center).solid and game.lab.queries.point(paint).material!=8)
	assert(await game.lab.save())
	game.home()
	game.browse(true)
	await get_tree().process_frame
	if DisplayServer.get_name()!="headless":
		await capture("saves")
	game.browser.close()
	await get_tree().process_frame
	game.browse(false)
	await get_tree().process_frame
	var cancelled: Plan = game.browser.active
	var cancel_start := Time.get_ticks_usec()
	game.browser.seed_input.text = "155"
	game.browser.request()
	await get_tree().process_frame
	assert(cancelled.cancelled)
	while game.browser.active==cancelled:
		await get_tree().process_frame
	print("CANCEL us ",Time.get_ticks_usec()-cancel_start)
	while game.browser.cursor<0:
		await get_tree().process_frame
	assert(game.browser.chart.plan.heights==plan.heights)
	if DisplayServer.get_name()!="headless":
		await capture("preview")
		game.browser.mode.select(23)
		game.browser.mode.item_selected.emit(23)
		await capture("relief")
		game.browser.mode.select(0)
		game.browser.mode.item_selected.emit(0)
	game.browser.advanced.show()
	game.browser.locks[0].button_pressed = true
	game.browser.locks[4+7].button_pressed = true
	game.browser.favorite()
	game.browser.shuffle(-1)
	while game.browser.cursor<1:
		await get_tree().process_frame
	assert(game.browser.chart.plan.land==plan.land and game.browser.chart.plan.geo_seed!=plan.geo_seed)
	for index: int in Island.GROUPS[0]+[7]:
		assert(game.browser.chart.plan.settings[index]==plan.settings[index])
	if DisplayServer.get_name()!="headless":
		await capture("controls")
	game.browser.compare()
	if DisplayServer.get_name()!="headless":
		await capture("compare")
	game.browser.back()
	game.browser.recipes()
	assert(game.browser.gallery.visible)
	game.browser.back()
	game.browser.move(-1)
	var folder := DirAccess.open(Recipes.DIRECTORY)
	var path := Recipes.DIRECTORY+folder.get_files()[0]
	var recipe := Recipes.read(path)
	assert(recipe and recipe.locks[0] and recipe.locks[11])
	recipe.name = "Second chart"
	assert(Recipes.save(recipe) and folder.get_files().size()==2)
	recipe.name = "First chart"
	assert(Recipes.save(recipe,path) and Recipes.read(path).name==recipe.name)
	game.browser.load_recipe(recipe,true)
	while game.browser.active or game.browser.queued:
		await get_tree().process_frame
	assert(game.browser.title.text=="First chart" and folder.get_files().size()==3)
	game.browser.unlock()
	assert(not game.browser.locks[0].button_pressed)
	var fail := recipe.duplicate()
	fail.chart = "0".repeat(64)
	game.browser.load_recipe(fail,true)
	while game.browser.active or game.browser.queued:
		await get_tree().process_frame
	assert(game.browser.status.text.contains("differs") and folder.get_files().size()==3)
	assert(game.browser.chart.plan.info==plan.info)
	game.browser.randomize_seed()
	await get_tree().process_frame
	var interrupted: Plan = game.browser.active
	assert(interrupted and game.browser.explore.disabled)
	game.browser.close()
	await get_tree().process_frame
	assert(interrupted.cancelled and not is_instance_valid(game.browser))
	for current: World in [world,other,river,world]:
		var store := preload("../production/checkpoint.gd").new()
		assert(store.open(current,current.uid,true))
		var data := store.configuration
		game.browse(true)
		start = Time.get_ticks_msec()
		game.browser._queue(data[3],data[9],{"id":current.uid,"data":data})
		while is_instance_valid(game.browser):
			await get_tree().process_frame
		while game.loading:
			await get_tree().process_frame
		terrain = game.lab
		print("RESTORE ",Time.get_ticks_msec()-start," ",walker.position)
		assert(terrain.queries.point(center).solid==(current!=world))
		assert(terrain.config.metadata()==current.metadata())
		assert(terrain.config.plan.water.quads==current.plan.water.quads)
		if current==world:
			assert(terrain.queries.point(paint).material==8)
			assert(pose==[walker.position,walker.rotation,cam.rotation])
		await settle()
		game.home()
		await get_tree().process_frame
	assert(not is_instance_valid(terrain))
	print("ISLAND VERIFY PASS")


func traverse(duration: float, plan: Plan, fixed_replay := false) -> void:
	var start := Time.get_ticks_usec()
	var last := start
	var trace := 0
	var prev := walker.position
	var heading := walker.rotation.y+PI
	var airborne := false
	var last_turn := -1.
	var path := PackedVector3Array()
	if duration>=150 and plan.version>=2:
		path = plan.route
	var waypoint := 1
	var ground := 0
	var peak_pool := 0.
	var peak_rss := Vector2i.ZERO
	var phase_start := start
	var on_floor := 0
	var stops := ["Creek","Pond","Wetland","Outlet","Seasonal","Spring","Bluff","Valley","Meadow","Harbor"]
	stops.append_array(ground_stops.keys())
	var phases := {"WALK":[],"SPRINT":[],"MOVE":[],"EDIT":[],"CLIMB":[]}
	var last_counts: Array = terrain.counts()
	var checkpoint := prev
	var check_time := 0.
	var stationary := 0.
	var jumps := 0
	var edit_ray: PhysicsRayQueryParameters3D
	var edit_height := 0.
	var stalls := 0
	var progress_at := 0.
	var best_distance := INF
	var edit_time := -5.
	var edit_ok := false
	var history_step := 0
	var detail_route := OS.get_environment("DETAIL_ROUTE")=="1"
	var rock_trial: RefCounted
	if terrain.rocks and detail_route:
		rock_trial = preload("rock_route.gd").new(terrain,235. if duration>=900 else 2.)
	var reversal := 0
	var move_time := -5.
	var detour := 0.
	var steering := 0.
	var edited := false
	var visit := 0
	var wet_frames := 0
	var loading_frames := 0
	trace_floor = true
	Input.action_press("north")
	while true:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var t := frames.size()/60. if fixed_replay else (now-start)*.000001
		frames.append((now-last)*.001)
		last = now
		var counts: Array = terrain.counts()
		var phase := "AIR"
		if t<duration*.8:
			phase = "SPRINT" if Input.is_action_pressed("sprint") else "WALK"
			if waypoint<path.size() and t<270:
				phase = "CLIMB"
			if game.loading or t-move_time<2.:
				phase = "MOVE"
			elif t-edit_time<2.:
				phase = "EDIT"
			phases[phase].append(frames[-1])
		if frames[-1]>32:
			var stats := VoxelEngine.get_stats()
			print("OUTLIER ",t," ",phase," ",frames[-1]," at ",walker.position," delta mesh/data/jobs ",
				[counts[0]-last_counts[0],counts[1]-last_counts[1],counts[2]-last_counts[2]]," tasks ",stats.tasks,
				" mem ",stats.memory_pools.std_current," pool ",counts[3]," static ",OS.get_static_memory_usage(),
				" draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				" physics ",Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)," water us ",terrain.freshwater.rebuild_us if terrain.freshwater else 0)
		last_counts = counts
		if counts[2]>jobs:
			jobs = counts[2]
			peak_pool = counts[3]
			peak_rss = memory()
		if t>=trace:
			if art_benchmark:
				assert(game.resolution()==Vector2i(1600,900))
				if ground_stops and t<duration*.8 and not game.loading:
					var xz := Vector2(walker.position.x,walker.position.z)
					print("FIELD ",trace," y ",walker.position.y," moisture ",plan.moisture[Plan.index(xz)]/255.," pitch ",cam.rotation.x)
				if detail_route:
					print("DETAIL ",trace,terrain.details.metrics())
					if terrain.rocks:
						print("GEO ",trace,terrain.rocks.metrics())
				print("RENDER ",trace," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
					" ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
			print("TRACE ",trace," m ",travel," p ",walker.position," RSS/HWM ",memory(),counts,
				" static ",OS.get_static_memory_usage()," pools ",VoxelEngine.get_stats().memory_pools)
			trace += 10
		if t>=duration:
			break
		if rock_trial and rock_trial.step(t):
			if game.loading:
				move_time = t
			prev = walker.position
			check_time = t
			checkpoint = prev
			ground += 1
			continue
		if t<duration*.8:
			if art_benchmark:
				cam.rotation.x = -.21-.62*pow(maxf(0.,sin(t*.18)),6.)
			if plan.version>=3 and (duration>=900 or art_benchmark):
				var visit_time := 135.+10.*visit if art_benchmark and duration<900 else 285.+110.*visit
				if detail_route and visit>=10:
					visit_time = 1330.+(visit-10)*35.
				elif visit>=10 and ground_stops:
					visit_time = 1340.+(visit-10)*52.
				if visit<stops.size() and t>visit_time and not game.loading:
					var label: String = stops[visit]
					visit += 1
					if plan.views.has(label) or label=="Harbor" or ground_stops.has(label):
						var site: Vector3 = plan.sites[0] if label=="Harbor" else ground_stops.get(label,plan.views.get(label))
						move_time = t
						terrain.relocate(site)
						print("VISIT ",label," ",site)
						prev = site
				if game.loading:
					prev = walker.position
					check_time = t
					checkpoint = prev
					move_time = t
					loading_frames += 1
					ground += 1
					continue
				var status: Dictionary = terrain.freshwater.immersion(walker.position,cam.global_position)
				wet_frames += int(status.feet)
			ground += 1
			if walker.is_on_floor():
				on_floor += 1
			var p := walker.position
			travel += p.distance_to(prev) if p.distance_to(prev)<2. else 0.
			prev = p
			Input.action_release("jump")
			if not edited and t>duration*.38 and not game.loading and walker.is_on_floor() and plan.version>=4:
				var cut := p+Vector3.RIGHT*5.
				cut.y = terrain.queries.elevation(Vector2(cut.x,cut.z))-.35
				edit_ok = terrain.editor.apply("dig",cut,1.5)
				edited = edit_ok
				if edit_ok:
					edit_ray = PhysicsRayQueryParameters3D.create(cut+Vector3.UP*4,cut-Vector3.UP*5,1,[walker.get_rid()])
					edit_height = cut.y
				edit_time = t
				print("EDIT ",t," ",cut," submitted ",edit_ok," cpu ",terrain.editor.cpu_us," water ",terrain.freshwater.rebuild_us)
			if detail_route and edited and history_step<2 and t-edit_time>.51*(history_step+1):
				if terrain.editor.history(history_step==1):
					print("HISTORY ",history_step," at ",t)
					history_step += 1
			if edit_ray:
				var hit := walker.get_world_3d().direct_space_state.intersect_ray(edit_ray)
				if hit and hit.position.y<edit_height-.6:
					print("EDIT COLLISION ms ",(t-edit_time)*1000.)
					edit_ray = null
				elif t-edit_time>2.:
					print("EDIT COLLISION timeout")
					edit_ray = null
			if t-check_time>=.85:
				var progress := p.distance_to(checkpoint)
				if progress<.38:
					stationary += t-check_time
					stalls += 1
					print("STALL ",t," ",p," ",phase," ",progress)
					if waypoint<path.size() and t<270:
						if stalls==1:
							detour = t+.55
							steering = 1.08
						elif stalls<=4:
							Input.action_press("jump")
							jumps += 1
						else:
							print("ABANDON ASCENT ",waypoint)
							path = PackedVector3Array()
					else:
						heading += 2.32
				check_time = t
				checkpoint = p
			if fmod(t,120.)>35.:
				Input.action_press("sprint")
			else:
				Input.action_release("sprint")
			if waypoint<path.size() and t<270:
				var delta := path[waypoint]-p
				var remaining := Vector2(delta.x,delta.z).length()
				if t-progress_at>8.:
					print("NO WAYPOINT PROGRESS ",t," ",waypoint)
					path = PackedVector3Array()
					continue
				if remaining<best_distance-.4:
					progress_at = t
					best_distance = remaining
					stalls = 0
				if remaining<1.25:
					best_distance = INF
					waypoint += 1
					if waypoint==path.size():
						print("CLIMBED ",t," ",walker.position," target ",plan.info.summit)
				else:
					heading = atan2(-delta.x,-delta.z)+(steering if t<detour else 0.)
				walker.rotation.y = heading
				continue
			if detail_route and t>303.+reversal*77.:
				heading += PI
				reversal += 1
				print("REVERSE ",t)
			var ahead := p+Vector3.FORWARD.rotated(Vector3.UP,heading)*24
			var i := Plan.index(Vector2(ahead.x,ahead.z))
			if t-last_turn>.45 and (plan.distance[i]<15 or absf(plan.heights[i]-p.y)>14 or (t>4 and walker.velocity.length()<.1 and walker.is_on_floor())):
				last_turn = t
				heading += 2.15
			heading += (.000102*frames[-1] if art_benchmark else .0017)*sin(t*.15)
			walker.rotation.y = heading
		else:
			if not airborne:
				airborne = true
				trace_floor = false
				print("MOVEMENT ",travel," stationary windows s ",stationary," jump requests ",jumps," edit ",edit_ok)
				print("SUPPORT ",support," wet frames ",wet_frames," loading frames ",loading_frames)
				report_phase("GROUND",frames.slice(0,ground),last-phase_start-int(frames[-1]*1000))
				if fixed_replay:
					Input.action_release("north")
					Input.action_release("sprint")
					return
				phase_start = now-int(frames[-1]*1000)
				walker.set_physics_process(false)
				cam.top_level = true
			var a := (t-duration*.8)*.023
			cam.position = Vector3(1400*sin(a),202+32*sin(a*4) if plan.version>=2 else 165+56*sin(a*4),1200*sin(a*2))
			cam.look_at(cam.position+Vector3(sin(a*5),-.58,cos(a*5)))
			terrain.viewer.position = cam.position
	Input.action_release("north")
	Input.action_release("sprint")
	report_phase("AIR",frames.slice(ground),last-phase_start)
	for label: String in phases:
		var subset: Array[float] = []
		subset.assign(phases[label])
		var elapsed := 0.
		for ms in subset:
			elapsed += ms
		report_phase(label,subset,roundi(elapsed*1000))
	print("PACING ",JSON.stringify(preload("world/pacing.gd").summarize(frames)))
	frames.sort()
	var n := frames.size()
	print("PEAK QUEUE ",jobs," RSS/HWM ",peak_rss," pool MiB ",peak_pool)
	print("RESULT frames=",n," fps=",n*1e6/(last-start)," p50,p95,p99,max ",[frames[ceili(n*.5)-1],frames[ceili(n*.95)-1],frames[ceili(n*.99)-1],frames[-1]]," jobs ",jobs," travel ",travel," grounded ",on_floor,"/",ground," memory ",memory())

func report_phase(label: String, sample: Array[float], us: int) -> void:
	if sample.is_empty():
		return
	var sorted := sample.duplicate()
	sorted.sort()
	var n := sorted.size()
	print(label," frames ",n," fps ",n*1e6/us," ms ",[sorted[ceili(n*.5)-1],sorted[ceili(n*.95)-1],sorted[ceili(n*.99)-1],sorted[-1]])


func meadow() -> void:
	# Recreate production travel view 6. Change one rendering variable per capture.
	for variant: String in ["base","smooth","band","precision","flat","legacy","normals"]:
		var world := World.new()
		if variant=="smooth":
			world.facets = 0.
		if variant=="band":
			world.band = 96
		assert(game.production(world))
		terrain = game.lab
		if variant in ["flat","precision","legacy","normals"]:
			var shader := Shader.new()
			var source: String = terrain.volume.material.shader.code
			if variant=="legacy":
				source = source.replace("face_weight *= 1. - smoothstep(.91,.98,up);","")
			elif variant=="normals":
				source = source.replace("float face_weight = facets","float face_weight = 0.")
			elif variant=="flat":
				source = source.get_slice("void fragment()",0).replace("shader_type spatial;","shader_type spatial; render_mode unshaded, fog_disabled;")
				source += "void fragment() { ALBEDO = vec3(0.,0.,0.); }"
			else:
				source = source.replace("p = (MODEL_MATRIX", "POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * (MODEL_MATRIX * vec4(VERTEX,1.))); p = (MODEL_MATRIX")
			shader.code = source
			terrain.volume.material.shader = shader
		await settle()
		terrain.relocate(terrain.locations[6])
		await settle()
		walker.rotation.y = 0
		cam.rotation.x = -.35
		await capture("meadow-"+variant)
		print(variant,walker.position)
		game.home()
	get_tree().quit()


func travel_test(plan: Plan) -> void:
	var masks := 0
	for lod in terrain.volume.lod_count:
		var block := Vector3i((walker.position/(16<<lod)).floor())
		for x in range(-4,5):
			for y in range(-2,3):
				for z in range(-4,5):
					var info: Dictionary = terrain.volume.debug_get_mesh_block_info(block+Vector3i(x,y,z),lod)
					if info.loaded and info.visual_active and info.meshed:
						assert(info.transition_mask==info.recomputed_transition_mask)
						masks += int(info.transition_mask!=0)
	assert(masks>0)
	print("TRANSITIONS ",masks)
	var phases := ["walk","sprint","reversal","summit","teleport"]
	if plan.version>=2:
		phases.append_array(["Valley","Country","Bluff","Ridge"])
	for phase: String in phases:
		if plan.version>=2 and plan.views.has(phase):
			terrain.relocate(plan.views[phase])
			await settle()
			assert(walker.is_on_floor() and walker.position.distance_to(plan.views[phase])<6)
			var grad: Vector2 = plan.gradient(Plan.index(Vector2(walker.position.x,walker.position.z)))
			walker.rotation.y = atan2(grad.x,grad.y) if phase=="Ridge" else atan2(grad.y,-grad.x)
		if phase=="summit":
			terrain.relocate(plan.info.summit)
			await settle()
		if phase=="teleport":
			var start := Time.get_ticks_msec()
			for j in 6:
				terrain.relocate(plan.sites[j])
				for i in 11:
					await get_tree().physics_frame
			terrain.relocate(plan.sites[0])
			await settle()
			print("TELEPORT ms ",Time.get_ticks_msec()-start," ",memory(),terrain.counts())
			continue
		if phase=="walk":
			walker.rotation.y += PI
		if phase!="summit":
			Input.action_press("north")
		if phase in ["sprint","reversal","Country"]:
			Input.action_press("sprint")
		var initial := walker.position
		var begin := Time.get_ticks_usec()
		var previous := begin
		frames.clear()
		for j in 300:
			if phase=="reversal" and j%30==0:
				walker.rotation.y += PI
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			frames.append((now-previous)*.001)
			previous = now
		report_phase(phase,frames,previous-begin)
		print("Displacement ",walker.position.distance_to(initial),terrain.counts())
		Input.action_release("north")
		Input.action_release("sprint")


func rocks(plan: RefCounted, cuts_only: bool) -> void:
	print("SCENE ",plan.key," ",plan.info.summit.y-1," ",plan.views)
	game.stats.hide()
	game.developer.set_process(false)
	game.controls.hud.hide()
	var shore := walker.position
	if not cuts_only:
		await capture("walk")
		await outcrop(plan)
	var water: Vector2 = plan.harbors[0].water
	var peak: Vector3 = plan.info.summit
	var rock: Vector3 = plan.views.Rock
	terrain.relocate(rock)
	await settle()
	assert(walker.is_on_floor())
	print("ROCK LOCATION ",rock," actual ",walker.position)
	var q = terrain.queries
	var center := walker.position+Vector3.RIGHT*4
	center.y = q.elevation(Vector2(center.x,center.z))-.65
	assert(terrain.editor.apply("dig",center,2.6))
	await settle()
	assert(not q.point(center).solid)
	game.controls.hud.hide()
	cam.look_at(center)
	await capture("cut")
	if cuts_only:
		return
	walker.set_physics_process(false)
	cam.top_level = true
	cam.near = .45
	await frame("bay",shore+Vector3.UP*195,Vector3(water.x,0,water.y))
	var bluff: Vector3 = plan.info.cliff
	var p := Vector2(bluff.x,bluff.z)
	var sea := Vector2.ZERO
	for j in 32:
		var offset := Vector2.from_angle(TAU*j/32)*61
		if plan.distance[Plan.index(p+offset)]<plan.distance[Plan.index(p+sea)]:
			sea = offset
	await frame("face",bluff+Vector3(sea.x,-16,sea.y),bluff-Vector3.UP*15)
	var toward := Vector3(plan.axis.x,0,plan.axis.y)
	await frame("massif",peak+toward*460+Vector3.UP*68,peak-Vector3.UP*74)
	await frame("summit",peak+Vector3.UP*4,plan.views.Valley)
	for label: String in ["Ridge","Valley","Country","Meadow"]:
		var site: Vector3 = plan.views[label]
		var aim := (peak-site).normalized()
		var offset := 154. if label=="Valley" else 86.
		var pos := site-aim*offset
		pos.y = maxf(plan.heights[Plan.index(Vector2(pos.x,pos.z))],site.y)+offset*.39
		await frame(label,pos,site+aim*44)
	var fog := cam.get_world_3d().environment.fog_density
	await overview()
	cam.get_world_3d().environment.fog_density = fog
	cam.top_level = false
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO
	cam.near = .06


func outcrop(plan: RefCounted) -> void:
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	var best := -INF
	var site := Vector3.ZERO
	for i in plan.SIZE:
		if plan.land[i]!=1 or plan.heights[i]<18:
			continue
		var slope: float = plan.gradient(i).length()
		var score: float = plan.grade[i]*minf(1.2,slope)*sqrt(plan.heights[i])
		if score>best:
			best = score
			site = plan.site_at(i)
	var g: Vector2 = plan.gradient(Plan.index(Vector2(site.x,site.z)))
	var pos := site-Vector3(g.x,0,g.y).normalized().rotated(Vector3.UP,.83)*35.
	pos.y = maxf(plan.heights[Plan.index(Vector2(pos.x,pos.z))]+6.,site.y+3.)
	await frame("Rock",pos,site)
	cam.top_level = false
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO


func frame(label: String, pos: Vector3, aim: Vector3) -> void:
	cam.position = pos
	cam.look_at(aim)
	terrain.viewer.position = pos
	for i in 30:
		await get_tree().physics_frame
	while terrain.counts()[2]:
		await get_tree().physics_frame
	await capture(label)


func _stored_channels(p: Vector3) -> PackedByteArray:
	var origin := World.block(World.cell(p))*16
	var data: VoxelBuffer = terrain.queries._read(origin,false)
	var bytes := PackedByteArray()
	for channel: int in [VoxelBuffer.CHANNEL_SDF,VoxelBuffer.CHANNEL_INDICES,VoxelBuffer.CHANNEL_WEIGHTS]:
		data.decompress_channel(channel)
		bytes.append_array(data.get_channel_as_byte_array(channel))
	assert(bytes.size()>=3*4096)
	return bytes


func restart(read: bool) -> void:
	for version in [1,2,3,4,5]:
		var path := "user://fixture%d.dat"%version
		if read:
			var fixture: Array = FileAccess.open(path,FileAccess.READ).get_var()
			game.browse(true)
			var data: Array = fixture[1]
			game.browser._queue(data[3],data[9],{"id":fixture[0],"data":data})
			while is_instance_valid(game.browser):
				await get_tree().process_frame
			await settle()
			terrain = game.lab
			assert(terrain.config.plan.version==version and terrain.config.metadata()==data)
			# Exact stored transform, then the live controller after gravity.
			assert(terrain.checkpoint.pose==[fixture[2],fixture[3],fixture[6]])
			assert(walker.position.distance_to(fixture[2])<.1 and walker.rotation.is_equal_approx(fixture[3]))
			assert(walker.eyes.rotation.is_equal_approx(fixture[6]))
			if version>=3:
				assert(terrain.freshwater.hidden.size()>0)
				assert(not terrain.freshwater.sample(fixture[5]).body_id)
			for pair: Array in fixture[4]:
				assert(not terrain.queries.point(pair[0]).solid)
				assert(terrain.queries.point(pair[1]).material==9)
				assert(_stored_channels(pair[0])==pair[2] and _stored_channels(pair[1])==pair[3])
		else:
			var plan: Plan = Plan.new() if version==1 else preload("../island/geology.gd").new()
			if version>=3:
				plan = preload("../island/hydrology.gd").new()
			if version>=4:
				plan = Island.new() if version==4 else preload("../island/bedrock.gd").new()
			assert(plan.generate(159 if version>=4 else 155))
			var world := World.new()
			world.use_plan(plan,"Restart")
			assert(game.production(world))
			terrain = game.lab
			await settle()
			var probes := []
			var destinations := [plan.info.summit]
			if version==2:
				destinations.append_array([plan.views.Ridge,plan.views.Rock])
			for site: Vector3 in destinations:
				terrain.relocate(site)
				await settle()
				var q = terrain.queries
				assert(walker.is_on_floor() and walker.position.distance_to(site)<5)
				var cut := walker.position+Vector3.RIGHT*5
				var spot := Vector2(cut.x,cut.z)
				cut.y = q.elevation(spot)-.5
				var paint := walker.position-Vector3.RIGHT*5
				paint.y = q.elevation(Vector2(paint.x,paint.z))-.45
				assert(q.point(cut).solid and q.point(paint).solid)
				assert(q.point(Vector3(cut.x,-94,cut.z),true).material==9)
				assert(q.point(cut-Vector3.UP*20,true).material==8)
				assert(terrain.editor.apply("dig",cut,2.4))
				assert(terrain.editor.apply("paint",paint,1.5,9))
				await settle()
				var change: Dictionary = q.geology(spot,plan)
				assert(change.modified and change.elevation<change.original_elevation-1)
				probes.append([cut,paint])
			var water_cut := Vector2.ZERO
			if version>=3:
				water_cut = await edit_pond(plan)
			terrain.relocate(plan.sites[0])
			await settle()
			for pair: Array in probes:
				assert(not terrain.brush.is_area_editable(AABB(pair[0]*2,Vector3.ONE)))
				assert(not terrain.queries.point(pair[0]).solid and terrain.queries.point(pair[1]).material==9)
			walker.rotation.y = 1.13
			walker.eyes.rotation.x = -.33
			var captured := [walker.position,walker.rotation,walker.eyes.rotation]
			assert(await terrain.save())
			for pair: Array in probes:
				pair.append(_stored_channels(pair[0]))
				pair.append(_stored_channels(pair[1]))
			var file := FileAccess.open(path,FileAccess.WRITE)
			file.store_var([world.uid,world.metadata(),captured[0],captured[1],probes,water_cut,captured[2]])
			file.close()
		game.home()
		await get_tree().process_frame
		print("RESTART PASS ",version," read ",read)


func hike(plan: RefCounted) -> void:
	var path: PackedVector3Array = plan.route
	if plan.version>=4:
		var alternative: PackedVector3Array = plan.access.walk_in(plan)
		if alternative:
			path = alternative
			print("CREST ",plan.key," endpoint ",path[-1]," distance ",path[-1].distance_to(plan.info.summit))
	if path.is_empty():
		print("NO APPROACH ",plan.key)
		return
	terrain.relocate(path[0])
	await settle()
	var waypoint := 1
	var last := walker.position
	var jumps := 0
	var best := INF
	var stale := 0
	var high := 0.
	var blocked := 0
	if plan.version>=4:
		for site: Vector3 in path:
			var sample: Dictionary = terrain.queries.surface(Vector2(site.x,site.z),true)
			high = maxf(high,sample.slope)
			blocked += int(sample.slope>walker.floor_max_angle)
		print("PROBES ",plan.key," steep ",blocked," max ",rad_to_deg(high))
	Input.action_press("north")
	Input.action_press("sprint")
	for tick in 18000:
		await get_tree().physics_frame
		Input.action_release("jump")
		if tick%60==59:
			if walker.position.distance_to(last)<1 and walker.is_on_floor():
				var top := 0.
				for j in walker.get_slide_collision_count():
					top = maxf(top,walker.get_slide_collision(j).get_angle())
				var probe: Dictionary = terrain.queries.surface(Vector2(walker.position.x,walker.position.z))
				print("BLOCKED ",walker.position," target ",path[waypoint]," slide deg ",rad_to_deg(top)," local deg ",rad_to_deg(probe.slope)," ready ",terrain.can_move(walker.position))
				jumps += 1
				Input.action_press("jump")
			last = walker.position
		var delta: Vector3 = path[waypoint]-walker.position
		if delta.length()<best-.25:
			best = delta.length()
			stale = 0
		stale += 1
		if stale>300:
			print("INACCESSIBLE ",plan.key," waypoint ",waypoint)
			break
		if Vector2(delta.x,delta.z).length()<1.25:
			waypoint += 1
			best = INF
			if waypoint==path.size():
				break
		else:
			walker.rotation.y = atan2(-delta.x,-delta.z)
	Input.action_release("north")
	Input.action_release("sprint")
	Input.action_release("jump")
	print("HIKE ",plan.key," jumps ",jumps," ",plan.key," ",waypoint,"/",path.size()," ",walker.position," ",plan.info.summit)
	if plan.version<4 or waypoint==path.size():
		assert(walker.position.distance_to(path[-1])<4)


func water_gallery(plan: RefCounted) -> void:
	plan.chart.save_png("res://benchmarks/hydro/%d.png"%plan.key)
	game.stats.hide()
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	cam.near = .18
	print("INSPECT ",plan.key," ",plan.settings.slice(16)," ",plan.water.sights)
	var accessible := 0
	for candidate: Dictionary in plan.harbors:
		var support_probe: Dictionary = terrain.queries.surface(candidate.shore,true)
		var depth: float = -terrain.queries.elevation(candidate.water,true)
		if support_probe.elevation>1. and support_probe.slope<.42 and depth>3.5 and plan.query(candidate.shore).flood<.6:
			accessible += 1
	print("HARBOR ",plan.key," ",accessible," of ",plan.harbors.size())
	for label: String in ["Pond","Creek","Seasonal","Cascade","Outlet","Spring","Wetland","Meadow","Ridge"]:
		if not plan.views.has(label):
			continue
		var site: Vector3 = plan.views[label]
		var aim := site-Vector3.UP
		var offset := 14. if label in ["Creek","Seasonal","Cascade","Spring","Outlet"] else 52.
		var local := Vector2(site.x,site.z)
		var dir: Vector2 = plan.gradient(Plan.index(local)).normalized()
		var away := dir.rotated(.65) if dir.length()>.2 else Vector2.RIGHT
		var pos := site+Vector3(away.x,0,away.y)*offset
		pos.y = maxf(site.y+offset*.56,plan.heights[Plan.index(Vector2(pos.x,pos.z))]+offset*.36)
		await frame("hydro-"+label,pos,aim)
	cam.top_level = false
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO


var trace_floor := false
var support := {"air":0,"miss":0,"no_support":0,"unmeshed":0,"steep":0,"rising":0,"max_gap":0.,"max_run":0,"below":0,"near":0,"fall":0}
var run := 0


func _physics_process(_delta: float) -> void:
	if not trace_floor or game.loading or walker.is_on_floor():
		run = 0
		return
	run += 1
	support.air += 1
	support.max_run = maxi(run,support.max_run)
	var p := walker.position
	var ray := PhysicsRayQueryParameters3D.create(p+Vector3.UP*.5,p-Vector3.UP*20,1,[walker.get_rid()])
	var hit := walker.get_world_3d().direct_space_state.intersect_ray(ray)
	if not terrain.can_move(p):
		support.unmeshed += 1
	if hit.is_empty():
		support.miss += 1
		ray.from = p+Vector3.UP*4.
		var extra := walker.get_world_3d().direct_space_state.intersect_ray(ray)
		if extra.is_empty():
			support.no_support += 1
		if support.miss<=12:
			print("RAY MISS ",p," velocity ",walker.velocity," high ",extra.get("position")," jobs ",terrain.counts()[2])
	else:
		support.max_gap = maxf(support.max_gap,p.y-hit.position.y)
		support.below += int(hit.position.y>p.y+.1)
		support.near += int(absf(hit.position.y-p.y)<.12)
		support.fall += int(walker.velocity.y<-.3)
		support.steep += int(hit.normal.y<cos(walker.floor_max_angle))
	support.rising += int(walker.velocity.y>0)


func edit_pond(plan: RefCounted) -> Vector2:
	var site: Vector3 = plan.views.Pond
	var point := Vector2(site.x,site.z)
	var grid = terrain.freshwater
	var water: Dictionary = grid.sample(point)
	assert(water.water_depth>.25)
	assert(grid.immersion(site-Vector3.UP*1.2,site).feet)
	assert(grid.immersion(site-Vector3.UP*3,site-Vector3.UP*1.3).camera)
	var bank := site
	for j in range(1,24):
		bank.x = site.x+j*2
		var sample: Dictionary = grid.sample(Vector2(bank.x,bank.z))
		if not sample.body_id or sample.water_depth<.7:
			break
	bank.y = terrain.queries.elevation(Vector2(bank.x,bank.z))+1
	terrain.relocate(bank)
	await settle()
	var cut := site
	cut.y = terrain.queries.elevation(point)-.3
	assert(absf(cut.y+.3-water.water_surface+water.water_depth)<.1)
	print("BOTTOM ",terrain.queries.point(cut))
	assert(terrain.queries.point(cut).material==4)
	assert(terrain.editor.apply("dig",cut,2.))
	assert(not grid.sample(point).body_id and plan.query(point).body_id)
	print("POND CUT ",cut," hidden ",grid.hidden.size()," cpu_us ",terrain.editor.cpu_us)
	return point


func bank_test(plan: RefCounted) -> void:
	for label: String in ["Creek","Seasonal","Wetland","Cascade","Outlet","Pond"]:
		var site: Vector3 = plan.views[label]
		var point := Vector2(site.x,site.z)
		var start := point+Vector2.RIGHT*7
		if label=="Pond":
			while terrain.freshwater.sample(start).water_depth>.1:
				start.x += 1
			point = start-Vector2.RIGHT*3
			start.x += 3
		var h: float = terrain.queries.elevation(start)
		terrain.relocate(Vector3(start.x,h+1,start.y))
		await settle()
		var cut := Vector3(point.x,terrain.queries.elevation(point)-.35,point.y)
		print("BANK ",label," at ",walker.position," cut ",cut," ",terrain.freshwater.sample(point))
		assert(walker.position.distance_to(cut)<18)
		assert(terrain.editor.apply("dig",cut,1.5))
		await settle()
		assert(terrain.editor.history())
		await settle()
		if label=="Creek":
			assert(terrain.freshwater.sample(point).body_id)
			assert(terrain.editor.apply("add",cut,1.5,7))
			assert(not terrain.freshwater.sample(point).body_id)
			await settle()
			assert(terrain.editor.history())
			await settle()
			assert(terrain.freshwater.sample(point).body_id)
		var immersed := 0
		var previous := Time.get_ticks_usec()
		var begin := previous
		frames.clear()
		walker.rotation.y = PI*.5
		Input.action_press("north")
		for j in 240:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			frames.append((now-previous)*.001)
			previous = now
			if game.loading:
				break
			immersed += int(terrain.freshwater.immersion(walker.position,cam.global_position).feet)
		Input.action_release("north")
		report_phase(label,frames,previous-begin)
		await settle()
		print("CROSS ",label," feet ",immersed," end ",walker.position)
	var deep: Vector3 = plan.views.Pond
	terrain.relocate(deep)
	await settle()
	await settle()
	print("RECOVERY ",walker.position," ",terrain.message)
	if plan.water.sample(Vector2(deep.x,deep.z)).water_depth>1.4:
		assert(walker.position.distance_to(plan.sites[0])<3)


func cost(plan: RefCounted) -> void:
	walker.set_physics_process(false)
	cam.top_level = true
	var pond: Vector3 = plan.views.Pond
	cam.position = pond+Vector3(12,18,25)
	cam.look_at(pond)
	terrain.viewer.position = cam.position
	for i in 180:
		await get_tree().physics_frame
	for visible: bool in [true,false,false,true]:
		terrain.freshwater.visible = visible
		for i in 60:
			await get_tree().process_frame
		var start := Time.get_ticks_usec()
		var previous := start
		frames.clear()
		for i in 800:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			frames.append((now-previous)*.001)
			previous = now
		report_phase("WATER %s"%visible,frames,previous-start)


func inspect(plan: Island) -> void:
	game.stats.hide()
	game.developer.set_process(false)
	game.controls.hud.hide()
	terrain.relocate(plan.sites[plan.access.primary])
	await settle()
	print("LANDING ",plan.key," ",walker.position," ",plan.access.terraces[plan.access.primary])
	await capture("field-walk")
	walker.set_physics_process(false)
	cam.top_level = true
	cam.near = .18
	var peak: Vector3 = plan.info.summit
	var port: Vector3 = plan.sites[plan.access.primary]
	var center: Vector2 = plan.harbors[plan.access.primary].water
	var bay := Vector3(center.x,0,center.y)
	await frame("field-harbor",bay+(bay-port)*.48+Vector3.UP*92.,port)
	var beach := 0
	var tip := 0
	var far := 0.
	for i in plan.cells:
		if plan.land[i]!=1 or plan.distance[i]>14:
			continue
		if not beach or plan.grade[i]<plan.grade[beach]:
			beach = i
		if plan.point(i).length()>far:
			far = plan.point(i).length()
			tip = i
	for label: String in ["summit","beach","peninsula","rock","Valley","Wetland","Pond","Creek","Ridge"]:
		var sites := {"summit":peak,"beach":plan.site_at(beach),"peninsula":plan.site_at(tip),"rock":plan.info.cliff}
		var site: Vector3 = sites.get(label,plan.views.get(label,Vector3.ZERO))
		if site==Vector3.ZERO or (label=="Wetland" and not plan.access.wet):
			continue
		var p := Vector2(site.x,site.z)
		var radius: float = {"summit":8.,"beach":22.,"peninsula":350.,"rock":72.,"Valley":170.,"Pond":85.,"Creek":12.}.get(label,76.)
		var dir := -plan.gradient(plan.index(p)).normalized()
		if label=="peninsula" or not dir.length():
			dir = p.normalized()
		var pos := p+dir*radius
		var h := maxf(plan.heights[plan.index(pos)],site.y)+radius*.48
		await frame("field-"+label,Vector3(pos.x,h,pos.y),site if label!="summit" else plan.views.get("Valley",port))
	var fog := cam.get_world_3d().environment.fog_density
	await overview()
	cam.get_world_3d().environment.fog_density = fog
	cam.top_level = false
	cam.near = .06
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO

# Sample a real harbor approach. An inaccessible target is a geographical result.
func corridor(plan: Island) -> void:
	var best := {}
	var name_text := ""
	for label: String in ["Village","Farm","Orchard","Valley","Approach","Remote"]:
		if not plan.access.routes.has(label):
			continue
		var candidate: Dictionary = plan.access.routes[label]
		if candidate.length>=64 and candidate["class"]<best.get("class",5):
			name_text = label
			best = candidate
	if best.is_empty():
		print("DISCONNECTED ",plan.key)
		return
	var route: PackedInt32Array = best.cells
	var first := plan.site_at(route[0])
	terrain.relocate(first)
	await settle()
	print("CORRIDOR START ",plan.key," planned ",first," actual ",walker.position)
	var end := mini(25,route.size())
	var max_delta := 0.
	var steep := 0
	for i in end:
		var probe: Dictionary = terrain.queries.surface(plan.point(route[i]),true)
		assert(not probe.is_empty())
		max_delta = maxf(max_delta,absf(probe.elevation-plan.heights[route[i]]))
		steep += int(probe.slope>.42)
	# The live spawn gate can reject a planned landing and send the player
	# elsewhere. Record that failure before testing the remaining approach.
	var entry := 0
	if walker.position.distance_to(first)>3.:
		print("REJECTED LANDING ",plan.key," offset ",walker.position.distance_to(first))
		entry = 1
		var next_site := plan.site_at(route[entry])
		terrain.relocate(next_site)
		await settle()
		if walker.position.distance_to(next_site)>3.:
			print("REJECTED SECOND SITE ",plan.key," ",next_site," ",walker.position)
			return
	var target := entry+1
	var last := walker.position
	Input.action_press("north")
	for tick in 5400:
		await get_tree().physics_frame
		if game.loading:
			break
		var delta := plan.point(route[target])-Vector2(walker.position.x,walker.position.z)
		if delta.length()<1.:
			target += 1
			if target==end:
				break
		else:
			walker.rotation.y = atan2(-delta.x,-delta.y)
		if tick%60==59:
			if walker.position.distance_to(last)<.5:
				print("CORRIDOR STOP ",plan.key," ",walker.position," next ",plan.point(route[target]),
					" contact count ",walker.get_slide_collision_count()," mesh ",terrain.can_move(walker.position))
				break
			last = walker.position
	Input.action_release("north")
	print("CORRIDOR ",plan.key," ",name_text," class ",best["class"]," length ",best.length,
		" vertical ",best.vertical," crossing cells ",best.crossings," first index ",entry," approach ",target-entry,"/",end-entry,
		" max original deviation ",max_delta," steep ",steep)
