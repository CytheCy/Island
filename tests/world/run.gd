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
		"display":DisplayServer.get_name(),"size":str(game.resolution()),"vsync":DisplayServer.window_get_vsync_mode()})
	for cycle in int(cfg.cycles):
		if not await _visit(cycle):
			get_tree().quit(1)
			return
	print("WORLD PASS")
	get_tree().quit()


func emit(row: Dictionary) -> void:
	print("WORLD ",JSON.stringify(row))


func _visit(cycle: int) -> bool:
	var plan := Bedrock.new()
	if not plan.generate(158):
		return false
	var world := World.new()
	world.use_plan(plan,"Disposable",plan.access.primary)
	world.distance = cfg.view
	var start := Time.get_ticks_usec()
	if not game.production(world):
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
	await settle()
	game.developer.set_process(false)
	game.controls.hud.hide()
	walker.set_physics_process(false)
	cam.top_level = true
	path.clear()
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
	emit({"cycle":cycle,"plan_ms":plan.plan_ms,"entry_ms":(Time.get_ticks_usec()-start)*.001,
		"nav_nodes":sim.routes.graph.get_point_count(),"route_m":8*(path.size()-1),"config":cfg})
	_pose(0.)
	for i in 70:
		await get_tree().process_frame
	if cfg.capture:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://benchmarks/world/"+output+".jpg")
	var ok := await _measure()
	cells.close()
	sim.delivery.release()
	var old: WeakRef = weakref(scene)
	var old_sim: WeakRef = weakref(sim)
	scene.free()
	sim = null
	cam.top_level = false
	cam.position = Vector3.UP*1.65
	cam.rotation = Vector3.ZERO
	game.home()
	for i in 300:
		await get_tree().process_frame
		if i>15 and not VoxelEngine.get_stats().memory_pools.voxel_used and not VoxelEngine.get_stats().tasks.values().max():
			break
	var stats := VoxelEngine.get_stats()
	emit({"exit_stats":stats,"rss_kib":memory().x})
	return ok and old_sim.get_ref()==null and old.get_ref()==null and not stats.memory_pools.voxel_used and not stats.tasks.values().max()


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
		unmeshed += int(not terrain.can_move(p))
		if not is_finite(_support(p)):
			misses += 1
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
		"jobs":stats.tasks,"details":[terrain.details.todo.size(),terrain.details.pending.size(),terrain.details.integrated_us,terrain.details.peak_us],
		"rocks":[terrain.rocks.todo.size(),terrain.rocks.placement_us,terrain.rocks.peak_us],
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
	var work := PackedInt64Array()
	var sums := {"sim_us":0,"animation_us":0,"main_us":0,"process_ms":0.,"physics_ms":0.,"draws":0.,"primitives":0.}
	var begin := Time.get_ticks_usec()
	var last := begin
	var next := 0
	var ms := 0
	var drawn := Engine.get_frames_drawn()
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
		sums.sim_us += moved-start
		sums.animation_us += animated-moved
		sums.main_us += main
		sums.process_ms += Performance.get_monitor(Performance.TIME_PROCESS)*1000.
		sums.physics_ms += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.
		sums.draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		sums.primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		var queued := 0
		for n: int in VoxelEngine.get_stats().tasks.values():
			queued += n
		worst_queue = maxi(worst_queue,queued)
		if ms>=next:
			_trace(ms)
			next += 5000
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var dt := (now-last)*.001
		frames.append(dt)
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
	frames.sort()
	work.sort()
	var count := frames.size()
	for key: String in sums:
		sums[key] /= float(count)
	emit({"frames":count,"elapsed_ms":ms,"fps":count*1000000./(last-begin),
		"p50":frames[ceili(count*.50)-1],"p95":frames[ceili(count*.95)-1],
		"p99":frames[ceili(count*.99)-1],"max":frames.back(),"over50":stalls,
		"mean":sums,"minute_max":bins,"longest":longest,"main_p95_us":work[ceili(count*.95)-1],"peak_main_us":worst_main,"peak_jobs":worst_queue,"travel":travel,
		"rays":probes,"patch_misses":patch_misses,"misses":misses,"unmeshed":unmeshed,"regions":regions.size(),
		"loaded":cells.loaded,"evicted":cells.evicted,"obsolete":cells.dropped,
		"promotions":sim.actors.entered,"demotions":sim.actors.left,"robot_on":sim.delivery.activations,
		"robot_off":sim.delivery.releases,"events":sim.processed,"steps":sim.steps,
		"ticks":sim.tick,"updates":scene.updates,"poses":scene.poses,"deferred":sim.deferred,
		"nav_deferred":sim.nav_deferred,"nav_requests":sim.routes.requests,"nav_us":sim.nav_us,"saves":sim.checkpoints,"save_us":sim.save_us})
	return Engine.get_frames_drawn()>drawn and sums.primitives>0
