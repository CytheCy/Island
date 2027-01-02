extends "../island_route.gd"
## This route never substitutes an offset ray for the center. Shape casts are
## independent observations. Only the actual controller moves in _walk.
const Support = preload("../../production/readiness.gd")
var space: PhysicsDirectSpaceState3D
var query := PhysicsShapeQueryParameters3D.new()
var wheel := SphereShape3D.new()
var failures := 0
var ray_misses := 0
var shape_misses := 0
var offsets := 0
var recovered := 0
var stable: Array[Vector3] = []


func _ready() -> void:
	await get_tree().physics_frame
	var home := OS.get_environment("ISLAND_TEST_HOME")
	if home.is_empty() or home!=OS.get_environment("XDG_DATA_HOME") or not OS.get_user_data_dir().begins_with(home+"/"):
		get_tree().quit(2)
		return
	space = walker.get_world_3d().direct_space_state
	query.collision_mask = 1
	query.exclude = [walker.get_rid()]
	wheel.radius = .16
	print("PHYSICS ",PhysicsServer3D.get_class())
	if OS.get_environment("COLD_EDIT")=="1":
		await _village()
	elif OS.get_environment("ROCK_SITES")=="1":
		for key: int in [155,158,845305,845306,845310,845530,845571,845643,845626,723520]:
			await _cliff(key)
	else:
		await _flat()
		await _village()
	print("CONTACT failures=",failures)
	get_tree().quit(int(failures!=0))


func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		if failures<10:
			push_error(reason)


func _cliff(key: int) -> void:
	var plan := preload("../../island/bedrock.gd").new()
	assert(plan.generate(key))
	var world := World.new()
	world.use_plan(plan,"Contacts",plan.access.primary)
	assert(game.production(world))
	terrain = game.lab
	await settle()
	terrain.relocate(plan.info.cliff)
	await settle()
	var rocks: Node = terrain.rocks
	var deadline := Time.get_ticks_msec()+25000
	while rocks.todo or terrain.counts()[2]:
		if Time.get_ticks_msec()>deadline:
			_check(false,"Rock contact drain "+str(key))
			break
		await get_tree().physics_frame
	var checked := 0
	var contacts := 0
	var crossing := 0
	for items: Dictionary in rocks.cells.values():
		for item: Dictionary in items.values():
			if item.owner<0:
				continue
			checked += 1
			for foot_at: Vector3 in item.contacts:
				var hit: Dictionary = rocks._hit(foot_at)
				if hit and foot_at.distance_to(hit.position)<.01:
					contacts += 1
				else:
					_check(false,"Changed contact %d %s"%[key,item.id])
			# Test the actual visible mesh against local terrain. The
			# placement transform alone doesn't establish intersection.
			var vertices: PackedVector3Array = item.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var below := false
			var above := false
			for vertex in vertices:
				var at: Vector3 = item.pose*vertex
				var hit: Dictionary = rocks._hit(at)
				if hit:
					below = below or at.y<hit.position.y-.01
					above = above or at.y>hit.position.y+.01
				if below and above:
					crossing += 1
					break
			_check(below and above,"Inspect rock %d %s"%[key,item.id])
	_check(contacts==5*checked,"Incomplete rock contacts")
	print("CLIFF ",key," owners ",checked," contacts ",contacts," intersecting ",crossing)
	game.home()
	await get_tree().physics_frame


func _ray(p: Vector3, span := 12.) -> Dictionary:
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(
		p+Vector3.UP*span,p-Vector3.UP*span*1.5,1,[walker.get_rid()]))


func _sweep(p: Vector3, shape: Shape3D, span := 12.) -> bool:
	query.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*(span+(.16 if shape==wheel else .9)))
	query.motion = Vector3.DOWN*span*2.5
	query.shape = shape
	var cast := space.cast_motion(query)
	return cast.size()==2 and cast[0]<1.


func _probe(p: Vector3) -> void:
	var hit := _ray(p)
	var swept := _sweep(p,walker.get_node("Body").shape)
	shape_misses += int(not swept)
	if not hit:
		ray_misses += 1
		var ray := PhysicsRayQueryParameters3D.create(p+Vector3.UP*12.,p-Vector3.UP*18.,1,[walker.get_rid()])
		recovered += int(not terrain.vertical_hit(ray).is_empty())
		if stable.size()<20:
			stable.append(p)
		for offset: Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			offsets += int(not _ray(p+offset*.05).is_empty())


func _walk() -> void:
	walker.rotation.y = PI*.25
	for sprint in [false,true]:
		if sprint:
			Input.action_press("sprint")
		for key: String in ["north","south","north","south"]:
			var from := walker.position
			Input.action_press(key)
			for i in (150 if sprint else 245):
				await get_tree().physics_frame
				_check(walker.is_on_floor() and not game.loading and walker.position.y>12.,"Lost floor")
			Input.action_release(key)
			_check(from.distance_to(walker.position)>12.,"Blocked "+str(from))
		Input.action_release("sprint")


func _flat() -> void:
	assert(game.production(World.new()))
	terrain = game.lab
	await settle()
	terrain.relocate(Vector3(4.,13.,4.))
	await settle()
	await _walk()
	var probe := Support.new(terrain)
	for v: float in [4.,7.,10.,25.,40.,50.,65.,80.,100.]:
		for slope: float in [-.1,0.,.1]:
			_check(is_equal_approx(probe.speed_limit(probe.stopping(v,slope),slope),v),"Brake inversion")
	for pedestrian: bool in [true,false]:
		for dir: Vector3 in [Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT,Vector3.BACK]:
			var travel_test := probe.corridor(Vector3(0,12.2,0),dir,12.,pedestrian)
			_check(travel_test.state==Support.State.SUPPORTED,"Flat corridor "+str(travel_test))
	for speed: float in [10.,14.4,25.,25.2,40.,50.,65.,80.,100.]:
		var distance := probe.stopping(speed/3.6)
		var prefix := probe.corridor(Vector3(-18.,12.2,0.),Vector3.RIGHT,distance,false)
		print("FLAT STOP ",speed," ",prefix)
		if speed<=65.:
			_check(prefix.state==Support.State.SUPPORTED,"Loaded flat wheel corridor")
	var key := InputEventKey.new()
	key.keycode = KEY_F3
	key.shift_pressed = true
	key.pressed = true
	game._input(key)
	game.next_update = 0
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.support_overlay!=null and game.support_overlay.samples.size()==25,"Overlay")
	if DisplayServer.get_name()!="headless":
		for i in 30:
			await get_tree().process_frame
		game.next_update = 0
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://benchmarks/world/support.png")
	game._input(key)
	game.stats.hide()
	for signum: int in [-1,1]:
		for i in range(-320,321):
			var x := i*.05*signum
			_probe(Vector3(x,12.2,x))
			_probe(Vector3(x,12.2,8.*signum))
	_check(shape_misses==0,"Flat capsule sweep")
	print("FLAT rays 2564 missed ",ray_misses," sweep failures ",shape_misses)
	var cut := Vector3(-8.,12.2,-8.)
	_check(terrain.editor.apply("dig",cut,2.),"dig")
	await _published(cut,false)
	_check(probe.station(cut,false).state==Support.State.GAP,"Dig misclassified")
	_check(probe.corridor(cut+Vector3.LEFT*4.,Vector3.RIGHT,8.,true).meters<4.,"Gap crossing")
	_check(not _sweep(cut,wheel,.4),"Gap incorrectly supported")
	var gap := PhysicsRayQueryParameters3D.create(cut+Vector3.UP*.4,cut-Vector3.UP*.4,1,[walker.get_rid()])
	_check(terrain.vertical_hit(gap).is_empty(),"Retry crossed the gap")
	_check(_sweep(cut+Vector3.RIGHT*2.5,wheel,.4),"Missing bank")
	_check(terrain.editor.apply("add",cut,2.),"fill")
	await _published(cut,true)
	_check(probe.station(cut,false).state==Support.State.OBSTACLE,"Fill misclassified")
	_check(probe.corridor(cut+Vector3.LEFT*4.,Vector3.RIGHT,8.,true).meters<4.,"Obstacle crossing")
	var cavity := Vector3(8.,9.5,-8.)
	_check(terrain.editor.apply("dig",cavity,2.),"Roof excavation")
	await _roof(cavity)
	var points := await _excavate()
	for i in 2:
		_check(await terrain.save(),"save")
		var world: World = terrain.config
		assert(game.production(world,true))
		terrain = game.lab
		await settle()
		_check(_sweep(cut,wheel,3.) and _ray(cut).get("position",Vector3.ZERO).y>13.,"restore")
		await _roof(cavity)
		var restored := Support.new(terrain)
		_check(restored.station(points[0],false,.55).state==Support.State.GAP,"Restored gap")
		for q in points:
			_check(not terrain.queries.point(q).solid and not _sweep(q,wheel,.3),"Excavation restore "+str(q))
	game.home()
	await get_tree().physics_frame


func _roof(center: Vector3) -> void:
	# Cast out of the cavity in both directions. An intact top surface
	# alone cannot establish that the underside or the floor was published.
	var deadline := Time.get_ticks_msec()+3000
	while Time.get_ticks_msec()<deadline:
		await get_tree().physics_frame
		var roof := space.intersect_ray(PhysicsRayQueryParameters3D.create(center,center+Vector3.UP*4.,1))
		var floor_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(center,center-Vector3.UP*4.,1))
		var top := _ray(center+Vector3.UP*2.7,1.)
		if not roof or not floor_hit or not top:
			continue
		var thickness: float = top.position.y-roof.position.y
		_check(thickness>.4 and thickness<1. and roof.normal.y<-.8,"Thin roof")
		_check(absf(floor_hit.position.y-7.5)<.2 and floor_hit.normal.y>.8,"Cavity floor")
		_check(_sweep(top.position,walker.get_node("Body").shape,1.),"Missing roof support")
		print("ROOF thickness ",thickness," floor ",floor_hit.position.y)
		return
	_check(false,"Cavity collision publication timeout")


func _excavate() -> Array[Vector3]:
	var points: Array[Vector3] = []
	walker.set_physics_process(false)
	var busy := 0
	for z: int in [-16,12,16]:
		for x in range(-14,15,2):
			terrain.viewer.position = Vector3(x,13.,z)
			await get_tree().physics_frame
			var p := Vector3(x,12.,z)
			var deadline := Time.get_ticks_msec()+3000
			while not terrain.editor.apply("dig",p,1.4):
				if Time.get_ticks_msec()>deadline:
					_check(false,"Edit gate "+str(p))
					return points
				await get_tree().physics_frame
			busy += int(terrain.counts()[2]>0)
			points.append(p)
	terrain.viewer.position = walker.position
	walker.set_physics_process(true)
	print("STREAM CUTS ",points.size()," busy ",busy," memory KiB ",memory())
	_check(terrain.editor.past.size()==16,"Undo cap")
	return points


func _published(p: Vector3, fill: bool) -> void:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec()-start<3000:
		await get_tree().physics_frame
		var hit := _ray(p)
		if hit and (hit.position.y>13. if fill else hit.position.y<11.):
			print("PUBLISHED fill ",fill," ms ",Time.get_ticks_msec()-start)
			return
	_check(false,"Collision publication timeout")


func _village() -> void:
	var plan := preload("../../island/bedrock.gd").new()
	assert(plan.generate(158))
	var world := World.new()
	world.use_plan(plan,"Seam",plan.access.primary)
	assert(game.production(world))
	terrain = game.lab
	await settle()
	await _late_collision()
	var p := Vector3(1332.75,plan.query(Vector2(1332.75,416)).height,416.)
	terrain.relocate(p)
	await settle()
	walker.set_physics_process(false)
	if OS.get_environment("COLD_EDIT")=="1":
		await _cold_edit(plan)
		game.home()
		for i in 40:
			await get_tree().physics_frame
		return
	ray_misses = 0
	shape_misses = 0
	offsets = 0
	recovered = 0
	stable.clear()
	for z: float in [408.,416.]:
		for i in 4096:
			_probe(Vector3(1312.+i/128.,p.y,z))
	print("SEAMS 8192 ray misses ",ray_misses," sweep failures ",shape_misses," side hits ",offsets," exact retries ",recovered)
	if stable:
		_edges(stable[0])
		var repeats := 0
		for i in 30:
			await get_tree().physics_frame
			for q in stable:
				repeats += int(not _ray(q))
		print("STATIONARY ",repeats,"/",stable.size()*30," ",terrain.counts())
	_check(shape_misses==0,"Seam support")
	_check(recovered==ray_misses,"Unresolved center on continuous ground")
	for speed: float in [0.,5.,15.,30.,50.,80.]:
		var mps := speed/3.6
		var distance := mps*.35+mps*mps/12.
		var unready := 0
		var unsupported := 0
		var samples := 0
		for direction: int in [-1,1,-1,1]:
			for i in 60:
				var center := p+Vector3.RIGHT*direction*mps*(i/60.-.5)
				terrain.viewer.position = center
				for j in range(ceili(distance)+1):
					var at := center+Vector3.RIGHT*direction*minf(j,distance)
					for x: float in [-1.3,1.3]:
						for z: float in [-.8,.8]:
							var q := at+Vector3(x,0,z)
							q.y = plan.heights[plan.index(Vector2(q.x,q.z))]+1.
							samples += 1
							if not terrain.can_move(q):
								unready += 1
							elif not _sweep(q,wheel):
								unsupported += 1
				await get_tree().physics_frame
		_check(unsupported==0,"Unsupported loaded wheel "+str(speed))
		print("WHEELS ",speed," stop_m ",distance," sampled ",samples," unready ",unready," unsupported ",unsupported)
	await _cold_edit(plan)
	game.home()
	for i in 40:
		await get_tree().physics_frame


func _edges(p: Vector3) -> void:
	print("EXACT ",p," shorter ",not _ray(p,5.).is_empty()," longer ",not _ray(p,18.).is_empty())
	for axis: Vector3 in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var hit := _ray(p+axis*.000244140625)
		if not hit:
			continue
		var rid: RID = hit.rid
		var shape := PhysicsServer3D.body_get_shape(rid,hit.shape)
		var xf := PhysicsServer3D.body_get_state(rid,PhysicsServer3D.BODY_STATE_TRANSFORM) as Transform3D
		xf *= PhysicsServer3D.body_get_shape_transform(rid,hit.shape)
		var data: Dictionary = PhysicsServer3D.shape_get_data(shape)
		var faces: PackedVector3Array = data.faces
		var intersections := 0
		for i in range(0,faces.size(),3):
			var a := xf*faces[i]
			var b := xf*faces[i+1]
			var c := xf*faces[i+2]
			# Closed triangle projection in scalar double precision. Native
			# segment tests themselves reject some points on shared edges.
			var ab := _side(a,b,p)
			var bc := _side(b,c,p)
			var ca := _side(c,a,p)
			if ab+bc+ca!=0. and (minf(ab,minf(bc,ca))>=0. or maxf(ab,maxf(bc,ca))<=0.):
				intersections += 1
				if intersections==1:
					print("TRI ",a,b,c)
		print("ULP ",axis," rid ",rid," hit ",hit.position," exact face hits ",intersections)


func _side(a: Vector3, b: Vector3, p: Vector3) -> float:
	return (b.x-a.x)*(p.z-a.z)-(b.z-a.z)*(p.x-a.x)


func _late_collision() -> void:
	# Simulate a drained mesh with no published physics for a saved landing.
	var saved := [walker.position,walker.rotation,walker.eyes.rotation]
	var mask: int = terrain.volume.collision_layer
	terrain.pending_pose = saved.duplicate()
	terrain.relocate(walker.position)
	terrain.volume.collision_layer = 0
	var deadline := Time.get_ticks_msec()+5000
	while game.loading and terrain.landing_trace.get("miss_ticks",0)<4 and Time.get_ticks_msec()<deadline:
		await get_tree().physics_frame
	terrain.volume.collision_layer = mask
	_check(game.loading and terrain.pending_pose==saved and not terrain.recovery_needed
		and terrain.landing_trace.get("miss_ticks",0)>=4,"Premature landing rejection")
	while game.loading and not terrain.recovery_needed and Time.get_ticks_msec()<deadline:
		await get_tree().process_frame
	_check(not game.loading and walker.position==saved[0] and walker.rotation==saved[1]
		and walker.eyes.rotation==saved[2],"Changed delayed pose")
	print("DELAYED LANDING ",terrain.landing_trace)


func _cold_edit(plan: RefCounted) -> void:
	# Reproduce the gallery's cross-island transfer without a settling wait.
	var point: Vector3 = plan.views.Meadow
	point.y = terrain.queries.elevation(Vector2(point.x,point.z),true)-.75
	terrain.viewer.position = point
	var delayed := 0
	var deadline := Time.get_ticks_msec()+30000
	while not terrain.editor.apply("dig",point,3.):
		_check(terrain.editor.past.is_empty(),"Rejected stroke changed history")
		if Time.get_ticks_msec()>deadline:
			_check(false,"Cold edit timeout")
			return
		if terrain.can_move(point):
			delayed += 1
		await get_tree().physics_frame
	_check(terrain.editor.past.size()==1,"Duplicate cold stroke")
	_check(not terrain.queries.point(point).solid,"Missing cold cut")
	for i in 20:
		await get_tree().physics_frame
	deadline = Time.get_ticks_msec()+10000
	while not terrain.editor.history():
		if Time.get_ticks_msec()>deadline:
			var box: AABB = terrain.editor.past.back()[0]
			print("COLD REFUSAL ",walker.position,terrain.viewer.position,box,terrain.counts(),
				terrain.brush.is_area_editable(box.grow(4)),terrain.volume.is_area_meshed(box,0))
			_check(false,"Cold cut undo")
			return
		await get_tree().physics_frame
	_check(terrain.queries.point(point).solid,"Cold cut restoration")
	print("COLD EDIT deferred after local mesh ",delayed)
