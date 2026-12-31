extends "art_route.gd"
## Find rare environments from seeded candidate records, then frame only
## accepted objects on the live collider. No forced objects in field plates.
const Distribution = preload("../art/rocks/distribution.gd")
const Views = preload("../art/views.gd")

func _ready() -> void:
	await get_tree().process_frame
	for key in [845306,158]:
		var plan := Island.new() if key==845306 else preload("../island/bedrock.gd").new()
		assert(plan.generate(key))
		var world := World.new()
		world.use_plan(plan,"Outcrops",plan.access.primary)
		assert(game.production(world))
		terrain = game.lab
		art = game.developer.presentation
		await settle()
		game.developer.set_process(false)
		game.controls.hud.hide()
		walker.set_physics_process(false)
		cam.top_level = true
		if key==845306:
			art.table.set_pixel(40,0,Color(-1.,0.,0.,0.))
			art.apply()
			Views.new(terrain).place("Cliff",cam,terrain)
			await _wait()
			await snap("../rocks/control-steep")
		else:
			await _field(world)
		cam.top_level = false
		cam.position = Vector3.UP*1.65
		cam.rotation = Vector3.ZERO
		art = null
		game.home()
		for i in 90:
			await get_tree().process_frame
			if i>12 and not VoxelEngine.get_stats().tasks.values().max():
				break
	print("END EXPLORATION")
	get_tree().quit()


func _wait() -> void:
	for j in 1800:
		await get_tree().process_frame
		if j<55 or terrain.counts()[2] or terrain.details.todo or terrain.details.pending:
			continue
		if not terrain.rocks or not terrain.rocks.todo:
			return
	assert(false)


func _field(world: World) -> void:
	var plan: RefCounted = world.plan
	var sites := Distribution.new(world)
	var choices := {"Meadow":[],"Scree":[],"Tide":[],"Erratic":[]}
	for i: int in plan.cells:
		var xz: Vector2 = plan.point(i)
		var cell := Distribution.address(Vector3(xz.x,0,xz.y))
		if plan.heights[i]>2. and i%7!=0:
			continue
		for c: Dictionary in sites.candidates(cell):
			var name := ""
			if c.height<1.3 and c.shore>.14 and c.length>.8:
				name = "Tide"
			elif c.height>5 and c.talus>.58 and c.length>.95:
				name = "Scree"
			elif c.height>10 and plan.grade[i]<.52 and plan.soil[i]>1. and c.length>1.54:
				name = "Meadow"
			elif c.length>6.:
				name = "Erratic"
			if name and choices[name].size()<50:
				choices[name].append(c)
		if sites.cache.size()>400:
			sites.cache.clear()
	for label: String in choices:
		var candidates: Array = choices[label]
		candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.length>b.length)
		print("CANDIDATES ",label," ",candidates.size())
		for i in mini(candidates.size(),5):
			var c: Dictionary = candidates[i]
			var p := Vector3(c.p.x,c.height,c.p.y)
			terrain.viewer.position = p
			await _wait()
			var best := {}
			for items: Dictionary in terrain.rocks.cells.values():
				for item: Dictionary in items.values():
					var pos: Vector3 = item.pose.origin
					if pos.distance_to(p)>13.:
						continue
					if label=="Tide" and (pos.y>.12 or pos.y< -item.length*.21):
						continue
					if label=="Scree" and item.talus<.36:
						continue
					if label=="Meadow" and plan.query(item.p).rock>.57:
						continue
					if not best or item.length>best.length:
						best = item
			if best and (label!="Erratic" or best.length>=6.):
				await _frame(label,best)
				break
	var roof := Vector3(-1174,14.6,-898.5)
	terrain.viewer.position = roof
	await _wait()
	for j in 4:
		cam.position = roof+Vector3.UP*1.54
		cam.look_at(cam.position+Vector3.FORWARD.rotated(Vector3.UP,j*PI*.5))
		await snap("../rocks/roof-%d"%j)


func _frame(label: String,item: Dictionary) -> void:
	var point: Vector3 = item.pose.origin
	print("STUDY ",label," ",point," ",item.length," ",item.key," ",item.talus)
	var downhill := Vector3(item.pose.basis.y.x,0,item.pose.basis.y.z).normalized()
	if downhill.length()<.5:
		downhill = Vector3.BACK
	for j in 3:
		var offset: Vector3 = downhill.rotated(Vector3.UP,(j-1)*.88)*(item.length*(1.14+j*.62)+1.)
		var ground: Dictionary = terrain.rocks._hit(point+offset)
		cam.position = point+offset
		cam.position.y = maxf(.55,ground.get("position",point).y+1.64)
		if j==1:
			cam.position.y = point.y+item.length*.84+2.1
		cam.look_at(point+Vector3.UP*item.length*.18)
		await snap("../rocks/%s-%d"%[label,j])
