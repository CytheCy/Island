extends "contact.gd"
const Readiness = preload("../../production/readiness.gd")
const Prediction = preload("prediction.gd")
const SPEEDS := [10.,14.4,25.,25.2,40.,50.,65.,80.,100.]
var plan := preload("../../island/bedrock.gd").new()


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
	assert(plan.generate(158))
	for band: int in [64,96,128]:
		await _trial(band)
	print("CONTACT failures=",failures)
	get_tree().quit(int(failures!=0))


func _trial(band: int) -> void:
	var world := World.new()
	world.use_plan(plan,"Forward",plan.access.primary)
	world.band = band
	assert(game.production(world))
	terrain = game.lab
	await settle()
	var p := Vector3(1332.75,plan.query(Vector2(1332.75,416)).height,416.)
	var predictor := Prediction.new(terrain)
	var start := Time.get_ticks_msec()
	terrain.relocate(p)
	var data := -1
	var mesh := -1
	var collision := -1
	var cold := predictor.query.station(p,false,4.)
	while game.loading:
		await get_tree().physics_frame
		var now := Time.get_ticks_msec()-start
		if data<0 and terrain.brush.is_area_editable(AABB(p*2.-Vector3.ONE*4,Vector3.ONE*9)):
			data = now
		if mesh<0 and terrain.can_move(p):
			mesh = now
		if collision<0 and _sweep(p,wheel):
			collision = now
		if now>35000 or terrain.recovery_needed:
			_check(false,"Cold transfer")
			return
	predictor.latency = maxf(mesh,collision)*.001
	print("COLD ",JSON.stringify({"band":band,"first":cold.state,"data_ms":data,"mesh_ms":mesh,
		"collision_ms":collision,"release_ms":Time.get_ticks_msec()-start,"counts":terrain.counts(),"rss":memory().x}))
	walker.set_physics_process(false)
	# Rock physics must still track the subject, even on a biased native request.
	terrain.rocks.subject = walker
	for bias: bool in [false,true]:
		for speed: float in SPEEDS:
			await _pass(p,speed,predictor,bias)
		await _corners(p,predictor,bias)
	if band==64:
		await _natural(p,predictor.query)
	game.home()
	for i in 40:
		await get_tree().physics_frame


func _pass(p: Vector3, speed: float, predictor: Prediction, bias: bool) -> void:
	var v := speed/3.6
	var distance := predictor.query.stopping(v)
	var unready := 0
	var unsupported := 0
	var samples := 0
	var lost := 0
	var peak := 0
	var min_distance := distance
	var aligned_bad := 0
	var max_lead := 0.
	var worst := 0
	var counts: Array = terrain.counts()
	for direction: int in [-1,1,-1,1]:
		for i in 60:
			var center := p+Vector3.RIGHT*direction*v*(i/60.-.5)
			walker.position = center
			counts = terrain.counts()
			peak = maxi(peak,counts[2])
			worst = maxi(worst,counts[1])
			var velocity := Vector3.RIGHT*direction*v
			var point := predictor.request(center,velocity,0.,1./60.,counts[2]) if bias else center
			terrain.viewer.position = point
			max_lead = maxf(max_lead,center.distance_to(point))
			var covered := 0.
			var failed := false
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
						else:
							continue
						failed = true
						lost += int(j==0)
						aligned_bad += int(i>=40)
				if not failed:
					covered = minf(j,distance)
			min_distance = minf(covered,min_distance)
			await get_tree().physics_frame
	_check(lost==0,"Immediate coverage")
	print("FORWARD ",JSON.stringify({"band":terrain.config.band,"bias":bias,"speed":speed,"stop":distance,
		"samples":samples,"unready":unready,"unsupported":unsupported,"near":lost,"late":aligned_bad,
		"minimum":min_distance,"cap":predictor.query.speed_limit(min_distance)*3.6,"jobs":peak,
		"data_blocks":worst,"lead":max_lead}))


func _natural(p: Vector3, probe: Readiness) -> void:
	for direction: Vector3 in [Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT,Vector3.BACK]:
		for pedestrian: bool in [false,true]:
			var hit := _ray(p)
			assert(hit)
			var before := Time.get_ticks_usec()
			var result := probe.corridor(hit.position,direction,50.,pedestrian)
			print("SWEEP ",direction," pedestrian ",pedestrian," ",result," us ",Time.get_ticks_usec()-before)
	# Select the narrowest mapped land strip above sea level.
	var narrow := -1
	var width := 513
	for z in range(1,511):
		var start := -1
		for x in 512:
			var i := z*512+x
			if plan.land[i]:
				if start<0:
					start = x
			elif start>=0:
				if x-start<width and plan.heights[i-1]>.1:
					width = x-start
					narrow = i-1
				start = -1
	assert(narrow>=0)
	for site: Vector3 in [plan.site_at(narrow),plan.views.Creek,plan.info.cliff]:
		terrain.viewer.position = site
		for i in 25:
			await get_tree().physics_frame
		var deadline := Time.get_ticks_msec()+20000
		while terrain.counts()[2] and Time.get_ticks_msec()<deadline:
			await get_tree().physics_frame
		var states := {}
		for x in range(-24,25):
			var q := site+Vector3.RIGHT*x
			q.y = plan.heights[plan.index(Vector2(q.x,q.z))]
			var status := probe.station(q,false,6.)
			var name: String = Readiness.LABELS[status.state]
			states[name] = states.get(name,0)+1
		print("STRIP ",site," width_cells ",width," ",states)


# Keep corners separate from the matched one-second reversals. Use a short
# square, accelerating out of each turn and sampling true graded support.
func _corners(p: Vector3, predictor: Prediction, bias: bool) -> void:
	terrain.viewer.position = p
	walker.position = p
	for i in 60:
		await get_tree().physics_frame
	var states := {}
	var actions := {}
	var peak := 0
	var missing := 0
	var grades := Vector2.ZERO
	var before := p
	for dir: Vector3 in [Vector3.LEFT,Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK]:
		for i in 90:
			var speed := minf(22.22,13.+i*.12)
			p += dir*speed/60.
			p.y = plan.heights[plan.index(Vector2(p.x,p.z))]+1.
			walker.position = p
			var jobs: int = terrain.counts()[2]
			peak = maxi(peak,jobs)
			var hit := _ray(p)
			if not terrain.can_move(p) or not hit:
				missing += 1
			var grade := 0.
			if hit:
				if i>0:
					grade = (hit.position.y-before.y)*60./speed
				before = hit.position
				grades = Vector2(minf(grade,grades.x),maxf(grade,grades.y))
				if i%15==0:
					var check := predictor.query.corridor(hit.position,dir,55.,false)
					var label: String = Readiness.LABELS[check.state]
					states[label] = states.get(label,0)+1
					var action: String = predictor.query.advice(check,speed,.25).action
					actions[action] = actions.get(action,0)+1
			terrain.viewer.position = predictor.request(p,dir*speed,grade,1./60.,jobs) if bias else p
			await get_tree().physics_frame
	print("CORNERS ",JSON.stringify({"bias":bias,"band":terrain.config.band,"grade":str(grades),"states":states,
		"advice":actions,"jobs":peak,"raw_or_unmeshed":missing}))
