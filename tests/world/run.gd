extends "../island_route.gd"

const Simulation = preload("simulation.gd")
const Proxies = preload("proxies.gd")
const Bedrock = preload("../../island/bedrock.gd")
const Residency = preload("residency.gd")
var cells: Residency
var sim: Simulation
var scene: Proxies
var cfg: Dictionary
var output: String
var path := PackedVector3Array()
var regions := {}
var probes := 0
var misses := 0
var patch_misses := 0
var unmeshed := 0
var worst_queue := 0
var worst_main := 0
var stalls := 0
var longest := {}
var bins := {}
var edges := {}
var swept := 0
var retried_hits := 0
var unresolved := {}
var foot := PhysicsShapeQueryParameters3D.new()
var released := 0
var cuts := {}
var old_plan: WeakRef
const SEEDS := [158,155,845305,845306,845310,845530,845571,845643,845626,723520]


func _ready() -> void:
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	if args.size()!=4 or OS.get_environment("ISLAND_TEST_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("ISLAND_TEST_HOME")+"/"):
		get_tree().quit(2)
		return
	cfg = JSON.parse_string(args[2])
	output = args[3].get_file()
	for key: String in cfg:
		if key!="case":
			cfg[key] = int(cfg[key])
	var adapter := RenderingServer.get_video_adapter_name()
	if DisplayServer.get_name()=="headless" or "llvmpipe" in adapter.to_lower():
		get_tree().quit(2)
		return
	emit({"renderer":RenderingServer.get_current_rendering_method(),"gpu":adapter,
		"display":DisplayServer.get_name(),"size":str(game.resolution()),"vsync":DisplayServer.window_get_vsync_mode(),"scale":get_viewport().scaling_3d_scale,"baseline_kib":memory().x})
	for cycle in int(cfg.cycles):
		if not await _visit(cycle):
			get_tree().quit(1)
			return
		if cfg.case=="retention":
			await get_tree().process_frame
			if old_plan.get_ref():
				push_error("Plan retained after exit")
				get_tree().quit(1)
				return
			_residence(cycle,"empty")
	print("WORLD PASS")
	get_tree().quit()


func emit(row: Dictionary) -> void:
	print("WORLD ",JSON.stringify(row))


func _visit(cycle: int) -> bool:
	var plan := Bedrock.new()
	var key: int = [158,845305,845530,845571,845643][cycle] if cfg.case=="explore" else 158
	if cfg.case=="retention":
		key = SEEDS[cycle%SEEDS.size()]
		old_plan = weakref(plan)
	if not plan.generate(key):
		return false
	var world := World.new()
	world.use_plan(plan,"Disposable",plan.access.primary)
	if cfg.case=="retention":
		world.uid = "revisit_%d"%key
	world.distance = cfg.view
	var start := Time.get_ticks_usec()
	if not game.production(world,cuts.has(key)):
		return false
	terrain = game.lab
	var retried := false
	while game.loading:
		if terrain.recovery_needed and not retried:
			emit({"landing_retry":terrain.message})
			retried = true
			game._retry_shore(-1)
		if terrain.recovery_needed or Time.get_ticks_usec()-start>30000000:
			push_error("Landing unavailable")
			return false
		await get_tree().physics_frame
	released = Time.get_ticks_usec()-start
	await settle()
	if cfg.case=="retention":
		if not await _switch(cycle,key):
			return false
	foot.shape = walker.get_node("Body").shape
	foot.collision_mask = 1
	foot.exclude = [walker.get_rid()]
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	path.clear()
	if cfg.case=="explore":
		_scan(plan)
	else:
		for index: int in plan.access.routes.Village.cells:
			path.append(plan.site_at(index))
	scene = Proxies.new()
	terrain.add_child(scene)
	scene.setup(cfg)
	scene.position = walker.position
	scene.rotation.y = walker.rotation.y
	cells = Residency.new(cfg.trees,cfg.plants,cfg.crops)
	sim = Simulation.new()
	sim.setup(cfg,plan,walker.position)
	emit({"cycle":cycle,"seed":key,"plan_ms":plan.plan_ms,"playable_ms":released*.001,"setup_us":terrain.preparation,"landing":terrain.landing_trace,"entry_ms":(Time.get_ticks_usec()-start)*.001,
		"nav_nodes":sim.routes.graph.get_point_count(),"route_m":8*(path.size()-1),"config":cfg})
	_pose(0.)
	for i in 70:
		await get_tree().process_frame
	if cfg.case=="explore":
		# Exclude the initial cross-island camera relocation. Preserve the
		# runtime counters for all subsequent crossings.
		var deadline := Time.get_ticks_msec()+30000
		while terrain.counts()[2] or not terrain.can_move(path[0]):
			if Time.get_ticks_msec()>deadline:
				push_error("Survey start unavailable")
				return false
			await get_tree().physics_frame
	if cfg.capture:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://benchmarks/world/"+output+".jpg")
	var viewport := get_viewport().get_viewport_rid()
	if cfg.timing:
		RenderingServer.viewport_set_measure_render_time(viewport,true)
	var ok := await _measure()
	if cfg.timing:
		RenderingServer.viewport_set_measure_render_time(viewport,false)
	cells.close()
	sim.delivery.release()
	var visit := [weakref(terrain),weakref(terrain.rocks.library),weakref(terrain.details),weakref(game.developer.presentation)]
	var old: WeakRef = weakref(scene)
	var old_sim: WeakRef = weakref(sim)
	scene.free()
	sim = null
	cam.top_level = false
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO
	var cleanup := Time.get_ticks_usec()
	game.home()
	var detached := Time.get_ticks_usec()-cleanup
	var deadline := cleanup+15000000
	var i := 0
	while Time.get_ticks_usec()<deadline:
		i += 1
		await get_tree().process_frame
		if i>15 and not VoxelEngine.get_stats().memory_pools.voxel_used and not VoxelEngine.get_stats().tasks.values().max():
			break
	var stats := VoxelEngine.get_stats()
	for ref: WeakRef in visit:
		if ref.get_ref()!=null:
			push_error("Retained visit "+str(ref.get_ref()))
			return false
	emit({"exit_stats":stats,"rss_kib":memory().x,"detach_us":detached,"drain_us":Time.get_ticks_usec()-cleanup})
	return ok and old_sim.get_ref()==null and old.get_ref()==null and not stats.memory_pools.voxel_used and not stats.tasks.values().max()


# Follow land strips 48 m apart, joining rows by axis-aligned 8 m steps.
# Use planned height only for the camera. Over water stay above the ocean.
func _scan(plan: Bedrock) -> void:
	var reverse := false
	var last := -1
	for z in range(6,506,6):
		var left := 0
		while left<512 and not plan.land[z*512+left]:
			left += 1
		if left==512:
			continue
		var right := 511
		while not plan.land[z*512+right]:
			right -= 1
		for x: int in ([right,left] if reverse else [left,right]):
			var goal := z*512+x
			if last<0:
				last = goal
				path.append(plan.site_at(last))
			while last!=goal:
				last += 512 if last/512!=z else signi(goal-last)
				var point := plan.site_at(last)
				point.y = maxf(1.,point.y)
				path.append(point)
		reverse = not reverse


func _support(p: Vector3) -> float:
	var ray := PhysicsRayQueryParameters3D.create(p+Vector3.UP*12,p-Vector3.UP*18,1,[walker.get_rid()])
	var hit := walker.get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if hit else NAN


func _pose(t: float) -> void:
	if cfg.speed:
		travel = t*cfg.speed/3.6
		var distance := pingpong(travel/8.,path.size()-1)
		var i := mini(floori(distance),path.size()-2)
		var p := path[i].lerp(path[i+1],distance-i)
		terrain.viewer.position = p
		walker.position = p
		scene.position = p
		scene.rotation.y = atan2(path[i].x-path[i+1].x,path[i].z-path[i+1].z)
		if fmod(travel/8.,2*(path.size()-1))>path.size()-1:
			scene.rotation.y += PI
		regions[sim.actors.grid.cell(p)] = true
		probes += 1
		var meshed: bool = terrain.can_move(p)
		unmeshed += int(not meshed)
		if not is_finite(_support(p)):
			misses += 1
			var ray := PhysicsRayQueryParameters3D.create(p+Vector3.UP*12.,p-Vector3.UP*18.,1,[walker.get_rid()])
			retried_hits += int(not terrain.vertical_hit(ray).is_empty())
			var edge := "other"
			for spacing: float in [.5,8.,16.]:
				if fmod(p.x,spacing)==0 or fmod(p.z,spacing)==0:
					edge = str(spacing)
			edges[edge] = edges.get(edge,0)+1
			foot.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*13.)
			foot.motion = Vector3.DOWN*30.
			var cast := walker.get_world_3d().direct_space_state.cast_motion(foot)
			if cast.size()==2 and cast[0]<1.:
				swept += 1
			else:
				var reason := "unmeshed"
				if meshed:
					var plan: RefCounted = terrain.config.plan
					reason = "land" if plan.land[plan.index(Vector2(p.x,p.z))] else "sea"
				unresolved[reason] = unresolved.get(reason,0)+1
				if unresolved[reason]<=5:
					emit({"shape_miss":str(p),"group":reason,"seconds":t})
			# Many waypoints lie exactly on block edges. Keep every center failure.
			var adjacent := 0
			for offset: Vector3 in [Vector3(.05,0,.05),Vector3(-.05,0,-.05)]:
				adjacent += int(is_finite(_support(p+offset)))
			patch_misses += int(adjacent==0)
			if misses<=4:
				emit({"ray_failure":str(p),"adjacent_hits":adjacent,"time":t})
		if cfg.robots:
			sim.delivery.update(terrain,p,sim.clock.now,_support)
	cam.global_transform = scene.global_transform
	cam.position.y += 1.65 if cfg.interior else 4.
	cam.rotate_object_local(Vector3.UP,.14*sin(t*.5))
	cam.rotate_object_local(Vector3.RIGHT,-.08 if cfg.interior else -.18)


func _trace(ms: int) -> void:
	var counts: Array = terrain.counts()
	var stats := VoxelEngine.get_stats()
	emit({"trace":ms,"unix":Time.get_unix_time_from_system(),"rss_kib":memory().x,"native":counts,"workers":stats.thread_pools,
		"stream":terrain.volume.get_statistics(),"godot_bytes":OS.get_static_memory_usage(),
		"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"physics_active":Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
		"jobs":stats.tasks,"details":[terrain.details.todo.size(),terrain.details.pending.size(),terrain.details.integrated_us,terrain.details.peak_us],
		"rocks":[terrain.rocks.todo.size(),terrain.rocks.placement_us,terrain.rocks.peak_us],
		"contacts":terrain.rocks.body.get_shape_owners().size(),"meshes":terrain.rocks.library.meshes.size(),
		"hulls":terrain.rocks.library.shapes.size(),"instances":terrain.details.batches.active,
		"pool":stats.memory_pools,"lifecycle":terrain.details.telemetry() if terrain.details.has_method("telemetry") else {},
		"boulders":terrain.rocks.telemetry() if terrain.rocks.has_method("telemetry") else {},
		"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),"regions":regions.size(),
		"cell_queue":cells.pending.size(),"resident":cells.resident.size(),"bands":sim.bands,"active":sim.local.size(),"events":sim.clock.heap.size(),
		"nav_due":sim.next_nav-sim.routes.requests,"deferred":sim.deferred,"ticks":sim.tick,
		"saves":sim.checkpoints,"misses":misses,"unmeshed":unmeshed})


func _measure() -> bool:
	frames.clear()
	regions.clear()
	probes = 0
	misses = 0
	patch_misses = 0
	unmeshed = 0
	worst_queue = 0
	worst_main = 0
	stalls = 0
	longest.clear()
	bins.clear()
	edges.clear()
	swept = 0
	retried_hits = 0
	unresolved.clear()
	var work := PackedInt64Array()
	var sums := {"sim_us":0,"animation_us":0,"main_us":0,"process_ms":0.,"physics_ms":0.,"draws":0.,"primitives":0.}
	var viewport := get_viewport().get_viewport_rid()
	sums.render_cpu_ms = 0.
	sums.render_gpu_ms = 0.
	var begin := Time.get_ticks_usec()
	var last := begin
	var peak_publish := 0
	var peak_worker := 0
	var next := 0
	var ms := 0
	var drawn := Engine.get_frames_drawn()
	var integration := PackedInt64Array()
	var last_integrated: int = terrain.details.integrated_us+terrain.rocks.placement_us
	while ms<cfg.duration*1000:
		var start := Time.get_ticks_usec()
		if cfg.trees or cfg.plants or cfg.crops:
			cells.request(walker.position)
			cells.integrate()
		sim.advance(ms-sim.clock.now,walker.position)
		var moved := Time.get_ticks_usec()
		scene.animate(ms)
		var animated := Time.get_ticks_usec()
		_pose(ms*.001)
		var main := Time.get_ticks_usec()-start
		worst_main = maxi(worst_main,main)
		work.append(main)
		if cfg.timing:
			sums.render_cpu_ms += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
			sums.render_gpu_ms += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		sums.sim_us += moved-start
		sums.animation_us += animated-moved
		sums.main_us += main
		sums.process_ms += Performance.get_monitor(Performance.TIME_PROCESS)*1000.
		sums.physics_ms += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.
		sums.draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		sums.primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		var queued := 0
		var native := VoxelEngine.get_stats()
		peak_publish = maxi(peak_publish,native.tasks.main_thread)
		peak_worker = maxi(peak_worker,native.thread_pools.general.active_threads)
		for n: int in native.tasks.values():
			queued += n
		worst_queue = maxi(worst_queue,queued)
		if ms>=next:
			_trace(ms)
			next += 5000
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var dt := (now-last)*.001
		frames.append(dt)
		var integrated: int = terrain.details.integrated_us+terrain.rocks.placement_us
		integration.append(integrated-last_integrated)
		last_integrated = integrated
		if dt>longest.get("ms",0.):
			longest = {"ms":dt,"at":ms,"main_us":main,"jobs":queued}
		var bucket := ms/60000
		bins[bucket] = maxf(bins.get(bucket,0.),dt)
		if dt>50:
			stalls += 1
			if stalls<=10 or main>50000:
				emit({"slow_ms":dt,"at":ms,"main_us":main,"queued":queued})
		last = now
		ms = floori((now-begin)*.001)
	_trace(ms)
	var pacing := preload("pacing.gd").summarize(frames)
	work.sort()
	integration.sort()
	var count := frames.size()
	for key: String in sums:
		sums[key] /= float(count)
	emit(pacing.merged({"integration_p95_us":integration[ceili(count*.95)-1],"integration_max_us":integration[-1],
		"edge_misses":edges,"shape_misses":unresolved,"swept_hits":swept,"exact_retries":retried_hits,
		"mean":sums,"minute_max":bins,"longest":longest,"main_p95_us":work[ceili(count*.95)-1],"peak_main_us":worst_main,"peak_jobs":worst_queue,"peak_publish":peak_publish,"peak_worker":peak_worker,"travel":travel,
		"rays":probes,"patch_misses":patch_misses,"misses":misses,"unmeshed":unmeshed,"regions":regions.size(),
		"loaded":cells.loaded,"evicted":cells.evicted,"obsolete":cells.dropped,
		"promotions":sim.actors.entered,"demotions":sim.actors.left,"robot_on":sim.delivery.activations,
		"robot_off":sim.delivery.releases,"events":sim.processed,"steps":sim.steps,
		"ticks":sim.tick,"updates":scene.updates,"poses":scene.poses,"deferred":sim.deferred,
		"nav_deferred":sim.nav_deferred,"nav_requests":sim.routes.requests,"nav_us":sim.nav_us,"saves":sim.checkpoints,"save_us":sim.save_us}))
	return Engine.get_frames_drawn()>drawn and sums.primitives>0


func _residence(cycle: int, phase: String) -> void:
	var fields := {}
	var file := FileAccess.open("/proc/self/status",FileAccess.READ)
	while not file.eof_reached():
		var line := file.get_line()
		var name := line.get_slice(":",0)
		if name in ["RssAnon","RssFile","RssShmem","VmRSS","VmSwap"]:
			fields[name] = line.to_int()
	emit({"residence":cycle,"phase":phase,"kib":fields,"static":OS.get_static_memory_usage(),
		"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"objects":Performance.get_monitor(Performance.OBJECT_COUNT),
		"pool":VoxelEngine.get_stats().memory_pools})


func _switch(cycle: int, key: int) -> bool:
	# Keep only coordinates across visits. Rebuild from the same seed and open
	# the private native checkpoint again after cycling through nine other worlds.
	if not cuts.has(key):
		var cut := walker.position-Vector3.UP*3.
		if not terrain.queries.point(cut).solid or not terrain.editor.apply("dig",cut,1.):
			push_error("Cannot excavate below landing")
			return false
		cuts[key] = cut
		if not await terrain.save():
			return false
	if terrain.queries.point(cuts[key]).solid:
		push_error("Missing excavation")
		return false
	var start := walker.position
	for quality: int in [0,2,1]:
		var owners: int = terrain.rocks.body.get_shape_owners().size()
		var before := walker.position
		game.options.set_value("game","Quality",quality)
		game.apply()
		if walker.position!=before or owners!=terrain.rocks.body.get_shape_owners().size():
			return false
		await get_tree().physics_frame
	if cycle%5==0:
		terrain.relocate(terrain.config.plan.info.summit)
		await settle()
		terrain.relocate(start)
		await settle()
	var deadline := Time.get_ticks_msec()+20000
	while terrain.counts()[2] or terrain.details.pending or terrain.details.todo or terrain.rocks.todo:
		if Time.get_ticks_msec()>deadline:
			return false
		await get_tree().physics_frame
	_residence(cycle,"settled")
	return true
