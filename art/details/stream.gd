extends Node3D
const Distribution = preload("distribution.gd")
const Support = preload("support.gd")
const Batches = preload("batches.gd")
const EDGE := Distribution.EDGE
const PROFILE := [
	{"Density":.29,"Distance":8.,"Geometry":0,"Shadows":0,"Budget":2500},
	{"Density":.67,"Distance":16.,"Geometry":1,"Shadows":0,"Budget":5000},
	{"Density":1.,"Distance":24.,"Geometry":2,"Shadows":1,"Budget":10000}
]
var settings := {}
var terrain: Node
var support: Support
var batches := Batches.new()
var cells := {}
var todo: Array[Vector2i] = []
var pending: Array[Distribution] = []
var domain := 0
var last_height := INF
var center := Vector2i.MAX
var invalidated := 0
var generated_us := 0
var integrated_us := 0
var completed := 0
var peak_us := 0
var quality := 1
var enabled := false
var limit := 0
var delay := 0
var debug: MeshInstance3D
var queued := {}
var cancelled := 0
var wait_peak := 0
var publish_peak := 0
var latency_peak := 0
var release_us := 0
var attach_us := 0
var placement_us := 0


func telemetry() -> Dictionary:
	var oldest := Time.get_ticks_usec()
	var ready := 0
	for stamp: int in queued.values():
		oldest = mini(oldest,stamp)
	for job in pending:
		oldest = mini(oldest,job.requested)
		ready += int(job.task<0 or WorkerThreadPool.is_task_completed(job.task))
	return {"oldest_us":Time.get_ticks_usec()-oldest,"ready":ready,"jobs":completed,
		"worker_us":generated_us,"wait_peak_us":wait_peak,"publish_peak_us":publish_peak,
		"latency_peak_us":latency_peak,"cancelled":cancelled,"release_us":release_us,
		"attach_us":attach_us,"placement_us":placement_us,"reads":support.reads,
		"read_us":support.read_us,"read_peak_us":support.peak_read_us,"capacity":batches.capacity}


func setup(land: Node, level: int, on: bool) -> void:
	terrain = land
	process_priority = 1 # The viewer and rock collision update first.
	support = Support.new(land)
	add_child(batches)
	terrain.editor.changed.connect(invalidate)
	configure(level,on)


func configure(level: int, on: bool, overrides := {}) -> void:
	var next: Dictionary = PROFILE[level].merged({"Stone":1.,"Gravel":1.,"Shell":1.,"Organic":1.,"Moss":1.,"Seed":0,"Cells":false}).merged(overrides,true)
	if next==settings and enabled==on and quality==level:
		return
	_clear()
	enabled = on
	quality = level
	settings = next
	batches.geometry = int(settings.Geometry)
	batches.shadows = int(settings.Shadows)
	domain = terrain.config.derive("decoration",int(settings.Seed))
	set_process(on)


func _clear() -> void:
	center = Vector2i.MAX
	queued.clear()
	cancelled += pending.size()
	cells.clear()
	todo.clear()
	for job in pending:
		job.stale = true
		if job.task>=0:
			WorkerThreadPool.wait_for_task_completion(job.task)
	pending.clear()
	batches.reset()
	if debug:
		debug.free()
		debug = null


func _exit_tree() -> void:
	_clear()


func _remove(key: Vector2i) -> void:
	var start := Time.get_ticks_usec()
	if cells.has(key):
		for item: Dictionary in cells[key]:
			batches.release(item)
		cells.erase(key)
	for job in pending:
		if job.cell==key:
			job.stale = true
	release_us += Time.get_ticks_usec()-start


func invalidate(area: AABB) -> void:
	if not enabled:
		return
	var box := Rect2(Vector2(area.position.x,area.position.z),Vector2(area.size.x,area.size.z)).grow(4.)
	for key: Vector2i in cells.keys():
		if box.intersects(Rect2(Vector2(key*EDGE),Vector2.ONE*EDGE)):
			_remove(key)
			todo.push_front(key)
			queued[key] = Time.get_ticks_usec()
			invalidated += 1
	delay = 4


func _schedule(key: Vector2i) -> void:
	center = key
	var radius := ceili(settings.Distance/EDGE)
	var width := 2*radius+1
	limit = floori(float(settings.Budget)/(width*width))
	if quality==0:
		limit = mini(limit,128)
	todo.clear()
	var previous := queued
	queued = {}
	var now := Time.get_ticks_usec()
	for old: Vector2i in cells.keys():
		if maxi(absi(old.x-key.x),absi(old.y-key.y))>radius:
			_remove(old)
	for z in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			var k := key+Vector2i(x,z)
			if not cells.has(k):
				todo.append(k)
				queued[k] = previous.get(k,now)
	todo.sort_custom(func(a: Vector2i,b: Vector2i) -> bool: return a.distance_squared_to(key)<b.distance_squared_to(key))
	if settings.Cells:
		_grid(radius)


func _grid(radius: int) -> void:
	if debug:
		debug.free()
	debug = MeshInstance3D.new()
	var lines := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffbe56")
	lines.surface_begin(Mesh.PRIMITIVE_LINES,mat)
	for x in range(-radius,radius+2):
		for z in range(-radius,radius+2):
			var p := Vector3(center.x+x,0,center.y+z)*EDGE
			lines.surface_add_vertex(p+Vector3.UP*224.)
			lines.surface_add_vertex(p-Vector3.UP)
	lines.surface_end()
	debug.mesh = lines
	add_child(debug)


func _process(_delta: float) -> void:
	var viewer: Vector3 = terrain.viewer.position
	var key := Distribution.address(Vector2(viewer.x,viewer.z))
	if absf(viewer.y-last_height)>18.:
		_clear()
	last_height = viewer.y
	if key!=center:
		if center==Vector2i.MAX or key.distance_squared_to(center)>4:
			delay = 4
		_schedule(key)
	if pending.is_empty() and todo.is_empty():
		return
	if terrain.get_parent().loading:
		return
	if delay>0:
		if terrain.counts()[2]==0:
			delay -= 1
		return
	var start := Time.get_ticks_usec()
	while pending.size()<2 and todo:
		var job := Distribution.new()
		job.cell = todo.pop_front()
		job.requested = queued[job.cell]
		queued.erase(job.cell)
		job.submitted = Time.get_ticks_usec()
		cells[job.cell] = []
		pending.append(job)
		var scale := maxf(settings.Stone,maxf(settings.Gravel,maxf(settings.Shell,maxf(settings.Organic,settings.Moss))))
		job.task = WorkerThreadPool.add_task(job.generate.bind(domain,settings.Density*scale,terrain.config.plan),false,"Island details")
	var job := pending.front() as Distribution
	if job.task>=0:
		if not WorkerThreadPool.is_task_completed(job.task):
			return
		WorkerThreadPool.wait_for_task_completion(job.task)
		job.task = -1
		generated_us += job.elapsed
		wait_peak = maxi(wait_peak,job.finished-job.elapsed-job.submitted)
		publish_peak = maxi(publish_peak,Time.get_ticks_usec()-job.finished)
		completed += 1
	if job.stale:
		cancelled += 1
		pending.pop_front()
		return
	var items: Array = cells[job.cell]
	for step in 40:
		if job.cursor>=job.candidates.size() or items.size()>=limit:
			latency_peak = maxi(latency_peak,Time.get_ticks_usec()-job.requested)
			pending.pop_front()
			break
		var stamp := Time.get_ticks_usec()
		var item := support.place(job.candidates[job.cursor],job.blocks,domain,settings)
		placement_us += Time.get_ticks_usec()-stamp
		job.cursor += 1
		if item:
			stamp = Time.get_ticks_usec()
			batches.insert(item)
			attach_us += Time.get_ticks_usec()-stamp
			items.append(item)
		if Time.get_ticks_usec()-start>800:
			break
	var elapsed := Time.get_ticks_usec()-start
	integrated_us += elapsed
	peak_us = maxi(peak_us,elapsed)


func metrics() -> String:
	if not enabled:
		return "\nGround details off"
	var camera := get_viewport().get_camera_3d()
	var visible_cells := 0
	var shown := 0
	for items: Array in cells.values():
		var before := shown
		for item: Dictionary in items:
			var p: Vector3 = item.transform.origin
			if camera and p.distance_to(camera.global_position)<item.reach and camera.is_position_in_frustum(p):
				shown += 1
		visible_cells += int(before!=shown)
	return "\nDetails Q%d ×%.2f   cells %d (~%d visible)   %d instances (~%d visible)   %d meshes   ~%.2f MiB buffers\n%d queued + %d jobs   %d invalidated   %d built   total worker %.2f ms   integrate %.2f ms (peak %.2f)"%[
		quality,settings.Density,cells.size(),visible_cells,batches.active,shown,batches.buckets.size(),batches.capacity*80./1048576.,
		todo.size(),pending.size(),invalidated,completed,generated_us*.001,integrated_us*.001,peak_us*.001]
