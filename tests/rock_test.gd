extends "ground_test.gd"
const Stream = preload("../art/rocks/stream.gd")
const FILE := "user://bedrock.dat"
var boulders: Stream


func _ready() -> void:
	await get_tree().process_frame
	var read := OS.get_cmdline_user_args()[2]=="rock_read"
	var plan := preload("../island/bedrock.gd").new()
	assert(plan.generate(845305))
	var world := World.new()
	var record: Array = FileAccess.open(FILE,FileAccess.READ).get_var() if read else []
	world.use_plan(plan,"Bedrock",plan.access.primary,record[0] if read else "")
	var start := Time.get_ticks_usec()
	assert(game.production(world,read))
	terrain = game.lab
	boulders = terrain.rocks
	await settle()
	await _drain()
	assert(walker.is_on_floor() and walker.get_collision_mask_value(3))
	print("ENTRY US ",Time.get_ticks_usec()-start," ",memory(),boulders.metrics())
	if read:
		for id in record[1]:
			if _snapshot().get(id)!=record[1][id]:
				print("DIFFERENT ",id," ",record[1][id]," ",_snapshot().get(id))
		assert(_snapshot()==record[1] and not terrain.queries.point(record[2]).solid)
		print("RESTORED ",record[1].size())
		if OS.get_environment("ROCK_STRESS")=="1":
			await _tunnel()
			await _landings(plan)
			await _dense(plan.views.Meadow)
	else:
		var anchor: Vector3 = plan.info.cliff
		terrain.relocate(anchor)
		await settle()
		await _drain()
		_lods(walker.position)
		var initial := _snapshot()
		print("NEAR ",walker.position," ",initial.size(),boulders.metrics())
		var target := _target()
		assert(target)
		if graphics and OS.get_environment("ROCK_STRESS")=="1":
			await _inspect(target)
		boulders.tune(true,"Supports")
		boulders.tune(true,"Collision")
		await get_tree().process_frame
		boulders.tune(false,"Supports")
		boulders.tune(false,"Collision")
		var pos: Vector3 = target.pose.origin
		var id: Vector2i = target.id
		assert(initial.has(id))
		var hit := _top(pos)
		print("HIT ",id," ",pos," top ",hit.position," normal ",hit.normal)
		var start_pose := walker.position
		# A stale save with its feet inside a convex owner must re-land.
		var blocked: Vector3 = hit.position-Vector3.UP*.24
		terrain.pending_pose = [blocked,Vector3.ZERO,Vector3.ZERO]
		terrain.relocate(blocked)
		await settle()
		assert(walker.is_on_floor() and walker.position.distance_to(blocked)>.16)
		print("RECOVERED ",blocked," to ",walker.position)
		terrain.relocate(hit.position+Vector3.UP*.35)
		await settle()
		assert(walker.is_on_floor() and walker.position.distance_to(hit.position)<.35)
		for level in [0,1,2]:
			boulders.quality = level
			boulders.last = Vector3.INF
			for i in 12:
				await get_tree().physics_frame
			assert(walker.is_on_floor() and walker.position.distance_to(hit.position)<.38)
		terrain.relocate(plan.sites[0])
		await settle()
		terrain.relocate(start_pose)
		await settle()
		await _drain()
		assert(_snapshot()==initial)
		var cut := pos-Vector3.UP*.35
		assert(terrain.editor.apply("dig",cut,2.))
		print("DIG US ",terrain.editor.cpu_us)
		await _drain()
		var edited := _snapshot()
		assert(not edited.has(id) and not _top(pos) and edited.size()>0)
		assert(terrain.editor.history())
		await _drain()
		assert(_snapshot()==initial and _top(pos))
		assert(terrain.editor.history(true))
		await _drain()
		assert(_snapshot()==edited and not _top(pos))
		start = Time.get_ticks_usec()
		assert(await terrain.save())
		print("SAVE US ",Time.get_ticks_usec()-start," kept ",edited.size(),boulders.metrics())
		var file := FileAccess.open(FILE,FileAccess.WRITE)
		file.store_var([world.uid,edited,cut])
		file.close()
	var weak: WeakRef = weakref(boulders.library)
	game.home()
	for j in 120:
		await get_tree().process_frame
		if j>15 and not VoxelEngine.get_stats().tasks.values().max():
			break
	assert(not weak.get_ref() and not walker.get_collision_mask_value(3))
	assert(not VoxelEngine.get_stats().memory_pools.voxel_used)
	print("END ROCK PASS ",read)
	get_tree().quit()


func _drain() -> void:
	for i in 1500:
		await get_tree().physics_frame
		if i>10 and not boulders.todo and not boulders.quiet and not terrain.counts()[2]:
			return
	assert(false,"Rock queue stalled")


func _top(p: Vector3) -> Dictionary:
	return walker.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(p+Vector3.UP*6.,p-Vector3.UP*2.,4))


func _target() -> Dictionary:
	for items: Dictionary in boulders.cells.values():
		for item: Dictionary in items.values():
			var pos: Vector3 = item.pose.origin
			var distance := walker.position.distance_to(pos)
			if item.owner<0:
				continue
			var hit := _top(pos)
			print("ROCK ",pos," ",distance," ",item.length," ",hit.get("normal")," ",hit.get("position"))
			if distance>15.8 or distance<6.6:
				continue
			if hit and hit.normal.y>.8 and hit.position.y>pos.y+.13:
				return item
	return {}


func _snapshot() -> Dictionary:
	var snapshot := {}
	for items: Dictionary in boulders.cells.values():
		for item: Dictionary in items.values():
			var p: Vector3 = item.pose.origin
			if p.distance_to(walker.position)>16.:
				continue
			assert(item.contacts.size()==5 and item.pose.basis.y.dot(p-item.contacts[0])<0.)
			assert(not snapshot.has(item.id))
			assert(item.length<.68 or item.owner>=0)
			snapshot[item.id] = [item.key,Vector3i((p*1000.).round())]
	return snapshot


func _inspect(item: Dictionary) -> void:
	game.developer.open_art()
	walker.set_physics_process(false)
	var panel: CanvasLayer = game.developer.art_lab
	var old := cam.transform
	var p: Vector3 = item.pose.origin
	var downhill := Vector3(item.pose.basis.y.x,0,item.pose.basis.y.z).normalized()
	cam.top_level = true
	cam.position = p+downhill*item.length*1.4+Vector3.UP*item.length*.82
	cam.look_at(p+Vector3.UP*.15)
	var owners := boulders.body.get_shape_owners()
	var restore: Dictionary = panel.rock_controls.duplicate()
	for mode: String in ["Geological shading","Default","Minerals","Moss and lichen","Collision","LOD"]:
		if mode!="Default":
			var value: Variant = false if mode=="Geological shading" else (true if mode in ["Collision","LOD"] else 2.)
			panel._rock_control(value,mode)
		if mode=="Collision":
			panel._rock_control(true,"Supports")
		await snap("../rocks/tuning-"+mode.replace(" ","-"))
		if mode=="Collision":
			panel._rock_control(false,"Supports")
		if mode!="Default":
			panel._rock_control(restore.get(mode,false),mode)
		assert(owners==boulders.body.get_shape_owners())
	cam.top_level = false
	cam.transform = old
	walker.set_physics_process(true)


func _tunnel() -> void:
	# Enter the flank along its uphill axis at the intersection of two
	# mesh boundaries. This runs only after verifying the restored edit.
	var xz := Vector2(1520,-1648)
	var surface: Dictionary = terrain.queries.surface(xz)
	var axis := -Vector3(surface.normal.x,0,surface.normal.z).normalized()
	var mouth := Vector3(xz.x,surface.elevation-.6,xz.y)
	var before := _snapshot()
	var points: Array[Vector3] = []
	var previous: Array[Dictionary] = []
	# Record the whole transect before any brush touches its neighbours.
	for i in 5:
		var point := mouth+axis*float(i)*1.45-Vector3.UP*i*.55
		points.append(point)
		previous.append(terrain.queries.point(point))
	for point: Vector3 in points:
		assert(terrain.editor.apply("dig",point,1.65))
		await _drain()
		assert(not terrain.queries.point(point).solid)
	var floor_sample: Dictionary = terrain.queries.point(points.back()-Vector3.UP*2.5)
	print("TUNNEL ",points," floor ",floor_sample)
	assert(floor_sample.solid and floor_sample.material>=7)
	for id in _snapshot():
		assert(before.has(id))
	if graphics:
		walker.set_physics_process(false)
		var old := cam.transform
		cam.top_level = true
		cam.position = mouth-axis*.3
		cam.look_at(points.back())
		await snap("../rocks/tunnel")
		cam.top_level = false
		cam.transform = old
		walker.set_physics_process(true)
	for i in points.size():
		assert(terrain.editor.history())
		await _drain()
	for i in points.size():
		assert(terrain.queries.point(points[i])==previous[i])


func _landings(plan: Island) -> void:
	for j in mini(plan.sites.size(),3):
		var site: Vector3 = plan.sites[j]
		terrain.relocate(site)
		await settle()
		assert(walker.is_on_floor() and walker.position.distance_to(site)<25.)
		var start := walker.position
		var heading := -Vector2(start.x,start.z)
		walker.rotation.y = atan2(-heading.x,-heading.y)
		Input.action_press("north")
		for i in 60:
			await get_tree().physics_frame
		Input.action_release("north")
		print("LANDING ",site," at ",start," walked ",walker.position.distance_to(start))
		assert(walker.position.distance_to(start)>.5)


func _dense(site: Vector3) -> void:
	# Synthetic stress only. Replace local candidate records with a tight
	# grid. Keep the ordinary support, stream, draw and physics paths.
	terrain.relocate(site)
	await settle()
	await _drain()
	game.options.set_value("game","Quality",2)
	game.apply()
	walker.set_physics_process(false)
	var p := walker.position
	var center := Stream.Distribution.address(p)
	boulders._schedule(center+Vector2i(32,32))
	assert(not boulders.body.get_shape_owners())
	for z in range(-10,10):
		for x in range(-10,10):
			var slot := center*4+Vector2i(x,z)
			var q := Vector2(slot)*2.+Vector2.ONE
			if q.distance_to(Vector2(p.x,p.z))<2.:
				continue
			var cell := Stream.Distribution.address(Vector3(q.x,0,q.y))
			var s: Dictionary = terrain.config.plan.query(q)
			var entries: Array = boulders.sites.cache.get_or_add(cell,[])
			entries.append({"p":q,"id":slot,"height":s.height,"angle":x*.547+z*.31,
				"sink":.05,"length":1.25,"hard":.7,"moist":s.moisture,"shore":0.,
				"key":posmod(x*19+z,110),"rank":.95})
	boulders._schedule(center)
	await _drain()
	var owners := boulders.body.get_shape_owners().size()
	assert(owners>100)
	cam.rotation.x = -.24
	if graphics:
		await snap("../rocks/dense")
	var intervals: Array[float] = []
	var start := Time.get_ticks_usec()
	var last := start
	for i in 240:
		walker.rotation.y += TAU/240.
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		intervals.append((now-last)*.001)
		last = now
	report_phase("DENSE",intervals,last-start)
	print("DENSE ",memory(),
		" draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		" prims ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),boulders.metrics())
	for i in 12:
		terrain.viewer.position = p+Vector3.RIGHT*(5. if i%2==0 else 0.)
		for j in 6:
			await get_tree().physics_frame
		assert(boulders.cells.size()<=121 and boulders.sites.cache.size()<=225)
	await _drain()
	assert(boulders.body.get_shape_owners().size()==owners)
	print("CYCLED ",memory(),boulders.metrics())
