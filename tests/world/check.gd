extends SceneTree
const Registry = preload("registry.gd")
const Clock = preload("clock.gd")
const Delivery = preload("delivery.gd")
const Regions = preload("regions.gd")
const Routes = preload("routes.gd")
const Bedrock = preload("../../island/bedrock.gd")


func _initialize() -> void:
	call_deferred("_test")


func _test() -> void:
	_pacing()
	_spatial()
	_schedule()
	_continuity()
	_cancel()
	for count: int in [100,500,1000,5000,10000,25000,50000]:
		_bench(count)
	var plan := Bedrock.new()
	assert(plan.generate(158))
	if OS.get_cmdline_user_args():
		assert(not OS.get_environment("ISLAND_TEST_HOME").is_empty())
		assert(OS.get_user_data_dir().begins_with(OS.get_environment("ISLAND_TEST_HOME")+"/"))
		_repeat(plan)
	var nav := Routes.new()
	var before := Time.get_ticks_usec()
	nav.build(plan)
	var built := Time.get_ticks_usec()
	for i in 500:
		assert(nav.request()>1)
	print("WORLD ",JSON.stringify({"nodes":nav.graph.get_point_count(),"build_us":built-before,
		"requests":nav.requests,"total_us":Time.get_ticks_usec()-built,"path_nodes":nav.steps}))
	print("WORLD PASS")
	quit()


func _pacing() -> void:
	var pacing := preload("pacing.gd")
	var intervals: Array[float] = [100.,25.,50.,33.,10.,120.]
	var result := pacing.summarize(intervals)
	assert(result.over25==4 and result.over33==3 and result.over50==2 and result.over100==1)
	assert(result.consecutive25==2 and result.p50==33. and result.p999==120.)
	assert(intervals[0]==100. and result.windows==0)
	intervals.clear()
	for i in 100:
		intervals.append(20.)
	for i in 100:
		intervals.append(10.)
	result = pacing.summarize(intervals)
	assert(result.windows==3 and result.below59==2 and result.longest_below59==2)


func _spatial() -> void:
	for edge: int in [8,16,32,64,128]:
		var grid := Regions.new(edge)
		assert(grid.cell(Vector3(-.01,0,-edge))==Vector2i(-1,-1))
		assert(grid.cell(Vector3(edge,0,0))==Vector2i(1,0))
		grid.invalidate(AABB(Vector3(-1,0,-1),Vector3.ONE*2),"dig",8)
		grid.invalidate(AABB(Vector3.ZERO,Vector3.ONE),"paint",1)
		var batch := grid.drain()
		assert(batch.size()==4 and grid.dirty.is_empty())
		assert(batch[Vector2i.ZERO].revision==2 and batch[Vector2i.ZERO].updates.navigation)
		assert(batch[Vector2i.ZERO].materials.size()==2)
	var data := Registry.new()
	data.populate([1,0,0,1])
	data.move(1,Vector3(-65,0,0))
	data.owner[0] = 2
	data.relations[1] = [2]
	assert(data.nearby(Vector3(-65,0,0),1.)==[0])
	data.move(1,Vector3.ZERO)
	assert(data.nearby(Vector3(-65,0,0),1.).is_empty())
	data.move(2,Vector3.ZERO)
	for i in 2:
		for distance: int in [0,54,65,180,600,1200]:
			data.classify(Vector3.RIGHT*distance)
			assert(data.levels.get(1,4)==[0,0,1,2,3,4][[0,54,65,180,600,1200].find(distance)])
			if distance==65:
				assert(data.levels[2]==0)
	assert(data.entered==4 and data.left==4)
	data.pinned[1] = 0
	var copy := Registry.new()
	copy.restore(data.snapshot())
	copy.classify(Vector3.LEFT*3000)
	assert(copy.levels[1]==0 and copy.owner[0]==2 and copy.relations[1]==[2] and copy.changed.has(1))


func _schedule() -> void:
	var clock := Clock.new()
	clock.schedule(80,2)
	clock.cancel(clock.schedule(20,1))
	clock.schedule(80,3)
	clock.schedule(15,4)
	clock.paused = true
	assert(clock.advance(500).is_empty() and clock.now==0)
	clock.rate = 4
	var copy := Clock.new()
	copy.restore(bytes_to_var(var_to_bytes(clock.snapshot())))
	assert(copy.paused)
	copy.paused = false
	clock.paused = false
	var due := copy.advance(20,2)
	due.append_array(copy.advance(0))
	assert(due==clock.advance(20) and due==[[15,4,4],[80,1,2],[80,3,3]])
	var ordered := Clock.new()
	for i in 1000:
		ordered.schedule((i*673)%31,i)
	var last := [-1,0]
	for event: Array in ordered.advance(100,1000):
		assert(event[0]>last[0] or (event[0]==last[0] and event[1]>last[1]))
		last = event
	assert(ordered.heap.is_empty())


func _continuity() -> void:
	var bot := Delivery.new()
	bot.id = 70
	bot.departure = 1000
	for i in 301:
		bot.route.append(Vector3(-1200+i*8,1,0))
	var base := Node3D.new()
	root.add_child(base)
	for i in 5:
		var now := 301000+i*1000
		var p := Vector3(i*4,1,0)
		assert(bot.expected(now)==p)
		bot.update(base,p,now,func(_p: Vector3) -> float: return 0.)
		assert(bot.visual and bot.visual.position.x==p.x)
		var old: WeakRef = weakref(bot.visual)
		bot.update(base,p,now,func(_p: Vector3) -> float: return NAN)
		assert(not old.get_ref())
		bot.update(base,p,now,func(_p: Vector3) -> float: return 0.)
		bot.update(base,p+Vector3.RIGHT*300,now,func(_p: Vector3) -> float: return 0.)
		assert(base.get_child_count()==0)
		var copy := Delivery.new()
		copy.restore(bytes_to_var(var_to_bytes(bot.snapshot())))
		assert(copy.id==70 and copy.expected(now)==p and copy.route[-1].x==1200.)
		bot = copy
	bot.blocked_at = 301000
	assert(bot.expected(900000)==Vector3.UP)
	base.free()


func _cancel() -> void:
	var stream := preload("residency.gd").new(150000,3000000,300000)
	stream.request(Vector3.ZERO)
	stream.integrate()
	assert(stream.key==Vector2i.ZERO)
	stream.request(Vector3(-1000,0,1000))
	stream.close()
	assert(stream.dropped==1 and stream.resident.is_empty() and stream.task==-1)
	stream.request(Vector3.ZERO)
	for i in 25:
		stream.integrate()
		stream._join()
	assert(stream.resident.size()==25)
	stream.request(Vector3.RIGHT*300)
	assert(stream.resident.is_empty() and stream.evicted==25)
	stream.close()


func _bench(n: int) -> void:
	var data := Registry.new()
	var mem := OS.get_static_memory_usage()
	var start := Time.get_ticks_usec()
	data.populate([n])
	var init := Time.get_ticks_usec()-start
	var allocated := OS.get_static_memory_usage()-mem
	start = Time.get_ticks_usec()
	var nearby := 0
	for i in 100:
		nearby += data.nearby(Vector3.RIGHT*i,50.).size()
	var lookup := (Time.get_ticks_usec()-start)/100.
	start = Time.get_ticks_usec()
	data.classify(Vector3.ZERO)
	var promote := Time.get_ticks_usec()-start
	var active := data.entered
	start = Time.get_ticks_usec()
	data.classify(Vector3.ONE*5000)
	var demote := Time.get_ticks_usec()-start
	assert(data.left==active)
	var cost := {}
	for count: int in [n,64,256]:
		start = Time.get_ticks_usec()
		for tick in 20:
			for row in mini(count,n):
				data.step((tick*count+row)%n,tick)
		cost[count] = (Time.get_ticks_usec()-start)/20.
	var queue := Clock.new()
	for i in n:
		queue.schedule(i*10,i+1)
	start = Time.get_ticks_usec()
	var due := queue.advance(639)
	for event: Array in due:
		data.step(event[2]-1,event[0])
	var events := Time.get_ticks_usec()-start
	var bot := Delivery.new()
	bot.route = PackedVector3Array([Vector3.ZERO,Vector3.RIGHT*8])
	start = Time.get_ticks_usec()
	for i in n:
		bot.expected(i%2000)
	var route := Time.get_ticks_usec()-start
	start = Time.get_ticks_usec()
	var bytes := data.snapshot()
	var save := Time.get_ticks_usec()-start
	var copy := Registry.new()
	start = Time.get_ticks_usec()
	copy.restore(bytes)
	var load_us := Time.get_ticks_usec()-start
	assert(copy.snapshot()==bytes)
	print("WORLD ",JSON.stringify({"n":n,"init_us":init,"static_bytes_per_row":float(allocated)/n,
		"lookup_us":lookup,"hits":nearby,"full":active,"promote_us":promote,"demote_us":demote,
		"tick_us":cost,"events64_us":events,"route_us":route,"serialize_us":save,
		"bytes":bytes.size(),"restore_us":load_us}))


func _repeat(plan: Bedrock) -> void:
	var cfg: Dictionary = JSON.parse_string(OS.get_cmdline_user_args()[0])
	for key: String in cfg:
		cfg[key] = int(cfg[key])
	cfg.checkpoint = 1
	var previous := PackedByteArray()
	for run in 2:
		var view := preload("proxies.gd").new()
		root.add_child(view)
		view.setup(cfg)
		var sim := preload("simulation.gd").new()
		sim.setup(cfg,plan,Vector3.ZERO)
		var begin := sim.delivery.route[0]
		for i in 60:
			sim.advance(50,begin)
			view.animate(sim.clock.now)
			sim.delivery.update(view,begin,sim.clock.now,func(p: Vector3) -> float: return p.y-1.)
		assert(sim.checkpoints==3 and sim.tick==60 and sim.routes.requests==12)
		assert(sim.clock.now==3000 and sim.delivery.visual and sim.delivery.activations==4)
		assert(sim.actors.entered==sim.local.size() and sim.actors.left==0)
		assert(sim.processed>0 and sim.deferred==0 and view.poses>0)
		var current := var_to_bytes([sim.actors.snapshot(),sim.clock.snapshot(),sim.delivery.snapshot()])
		if run:
			assert(current==previous)
		previous = current
		sim.delivery.release()
		var old: WeakRef = weakref(view.rigs[0])
		view.free()
		assert(old.get_ref()==null)
