extends RefCounted
## Copy immutable cell payloads for the nearest outstanding request. One task at a time.
const Regions = preload("regions.gd")
var grid := Regions.new(32)
var center := Vector2i.MAX
var desired := {}
var resident := {}
var pending: Array[Vector2i] = []
var queued := 0
var dropped := 0
var loaded := 0
var evicted := 0
var task := -1
var key := Vector2i.MAX
var stale := false
var payload := PackedVector2Array()
var trees := 0
var plants := 0
var crops := 0


func _init(tree_count: int, plant_count: int, crop_count: int) -> void:
	trees = tree_count
	plants = plant_count
	crops = crop_count


func request(p: Vector3) -> void:
	var next := grid.cell(p)
	if next==center:
		return
	center = next
	desired.clear()
	pending.clear()
	for x in range(-2,3):
		for z in range(-2,3):
			var cell := center+Vector2i(x,z)
			desired[cell] = true
			if not resident.has(cell) and (task<0 or key!=cell or stale):
				pending.append(cell)
	pending.sort_custom(func(a: Vector2i,b: Vector2i) -> bool:
		return a.distance_squared_to(center)<b.distance_squared_to(center))
	for cell: Vector2i in resident.keys():
		if not desired.has(cell):
			resident.erase(cell)
			evicted += 1
	if not desired.has(key):
		stale = true


func _generate(cell: Vector2i) -> void:
	# Synthetic uniform density over five million square meters, including test cells over water.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([158,cell])
	var result := PackedVector2Array()
	for count: int in [trees,plants,crops]:
		var expected := count*1024./5000000.
		for i in floori(expected+rng.randf()):
			result.append((Vector2(cell)+Vector2(rng.randf(),rng.randf()))*32.)
	payload = result


func integrate() -> void:
	if task>=0:
		if not WorkerThreadPool.is_task_completed(task):
			return
		_join()
	if pending:
		key = pending.pop_front()
		stale = false
		task = WorkerThreadPool.add_task(_generate.bind(key))
		queued += 1


func _join() -> void:
	WorkerThreadPool.wait_for_task_completion(task)
	task = -1
	if stale:
		dropped += 1
	else:
		resident[key] = payload
		loaded += 1
	payload = PackedVector2Array()


func close() -> void:
	if task>=0:
		stale = true
		_join()
	resident.clear()
	desired.clear()
	pending.clear()
	center = Vector2i.MAX
