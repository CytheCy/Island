extends RefCounted
const Registry = preload("registry.gd")
const Clock = preload("clock.gd")
const Routes = preload("routes.gd")
const Delivery = preload("delivery.gd")
var actors := Registry.new()
var objects := Registry.new()
var clock := Clock.new()
var routes := Routes.new()
var delivery := Delivery.new()
var cfg: Dictionary
var tick := 0
var processed := 0
var deferred := 0
var nav_us := 0
var checkpoints := 0
var next_save := 0
var save_us := 0
var local: Array = []
var last_check := -1
var steps := 0
var next_nav := 0
var nav_deferred := 0
var bands := [0,0,0,0,0]


func setup(options: Dictionary, plan: RefCounted, p: Vector3) -> void:
	cfg = options
	var counts := [cfg.humans,cfg.animals,cfg.robots,cfg.vehicles,cfg.boats]
	var visible := [cfg.people,cfg.herd,cfg.machines,cfg.traffic,cfg.vessels]
	actors.populate(counts,p)
	objects.populate([cfg.objects],p)
	var offset := 0
	for i in counts.size():
		for j in int(visible[i]):
			actors.pinned[offset+j+1] = 0
		offset += int(counts[i])
	if cfg.robots:
		delivery.id = cfg.humans+cfg.animals+1
		for cell: int in plan.access.routes.Village.cells:
			delivery.route.append(plan.site_at(cell))
	if cfg.nav:
		routes.build(plan)
	if cfg.hz:
		for row in actors.position.size():
			clock.schedule(1+(row*137)%60000,row+1)
	next_save = cfg.checkpoint*1000


func _promote(viewer: Vector3) -> void:
	actors.classify(viewer)
	local.clear()
	bands = [0,0,0,0,actors.position.size()-actors.levels.size()]
	for id: int in actors.levels:
		var level: int = actors.levels[id]
		bands[level] += 1
		if level==0:
			local.append(id-1)


func advance(ms: int, viewer: Vector3) -> void:
	for event: Array in clock.advance(ms):
		actors.step(event[2]-1,event[0])
		clock.schedule(event[0]+60000,event[2])
		processed += 1
	if clock.heap and clock.heap[0][0]<=clock.now:
		deferred += 1
	if cfg.hz and clock.now>=last_check:
		_promote(viewer)
		last_check = clock.now+500
	var target := floori(clock.now*float(cfg.hz)/1000.)
	for i in mini(4,target-tick):
		tick += 1
		for row: int in local:
			actors.step(row,tick)
			steps += 1
		# Stagger lower rates by ID. Iterate the regional set only once a second.
		if tick%int(cfg.hz)==0:
			for id: int in actors.levels:
				var level: int = actors.levels[id]
				if level and (tick/int(cfg.hz)+id)%[1,1,5,15][level]==0:
					actors.step(id-1,tick)
					steps += 1
	if tick<target:
		deferred += 1
	var start := Time.get_ticks_usec()
	next_nav = floori(clock.now*float(cfg.nav)/1000.)
	for i in mini(4,next_nav-routes.requests):
		routes.request()
	nav_us += Time.get_ticks_usec()-start
	nav_deferred += int(routes.requests<next_nav)
	if cfg.checkpoint and clock.now>=next_save:
		_checkpoint()
		next_save += int(cfg.checkpoint)*1000


func _checkpoint() -> void:
	var start := Time.get_ticks_usec()
	var file := FileAccess.open("user://synthetic.bin",FileAccess.WRITE)
	file.store_var([1,actors.snapshot(),objects.snapshot(),clock.snapshot(),delivery.snapshot(),tick])
	file.close()
	file = FileAccess.open("user://synthetic.bin",FileAccess.READ)
	var data: Array = file.get_var()
	assert(data[0]==1)
	var previous := actors.levels
	actors.restore(data[1])
	actors.levels = previous
	objects.restore(data[2])
	clock.restore(data[3])
	delivery.restore(data[4])
	tick = data[5]
	last_check = -1
	checkpoints += 1
	save_us += Time.get_ticks_usec()-start
