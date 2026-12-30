extends SceneTree
const Plan = preload("../island/plan.gd")
const World = preload("../production/world.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args:
		unit()
		quit()
		return
	var failed := 0
	for j in int(args[1]):
		var plan := Plan.new()
		var key := int(args[0])+j
		if not plan.generate(key):
			print("FAILED ",key,plan.error)
			failed += 1
			continue
		check_plan(plan)
		plan.chart.save_png("res://benchmarks/%d.png"%key)
		var file := FileAccess.open("res://benchmarks/%d.rf"%key,FileAccess.WRITE)
		file.store_buffer(plan.heights.to_byte_array())
		file.close()
		print("PLAN ",JSON.stringify([plan.info,plan.plan_ms,plan.draw_ms,plan.settings]))
	quit(1 if failed else 0)


func check_plan(plan: Plan) -> void:
	assert(plan.info.area>=4500000 and plan.info.area<=5500000)
	assert(plan.land.count(1)*64==plan.info.main and plan.info.main>=.97*plan.info.area)
	assert(plan.info.margin>=96 and plan.harbors.size()>0)
	for c in plan.harbors:
		var water := plan.query(c.water)
		assert(water.ocean and water.depth>=4 and water.distance<=-44 and c.shelter>=9)
		var shore := plan.query(c.shore)
		assert(shore.component==1 and shore.height>=2 and shore.inland>=20)
	for i in plan.land.size():
		assert((plan.heights[i]>0)==bool(plan.land[i]))
		assert(plan.heights[i]>-96 and plan.heights[i]<224)


func unit() -> void:
	for v in [[1],[1,0,0,0,0,0,2],[NAN,0,0,0,0,0,0],[0,0,0,0,-.1,0,0]]:
		assert(not Plan.new().generate(1,v))
	var p := Plan.new()
	assert(p.generate(-312))
	var world := World.new(-312)
	for domain: String in World.SYSTEMS:
		world.derive(domain,100)
	for v in [[0,0,0,0,0,0,0],[1,1,1,1,1,1,1],[1,0,1,0,1,0,1]]:
		var extreme := Plan.new()
		print("Extreme ",v)
		assert(extreme.generate(-2147483648,v))
		check_plan(extreme)
	var other := Plan.new()
	assert(other.generate(-312,p.settings))
	assert(p.info==other.info and p.heights==other.heights and p.chart.get_data()==other.chart.get_data())
	world.use_plan(p,"Round trip")
	assert(bytes_to_var(var_to_bytes(world.metadata()))==world.metadata())
	var old := world.metadata()
	old[2] += 1
	assert(not World.supports_island(old) and World.supports_island(world.metadata()))
	var graph := preload("../island/field.gd").new().island(p)
	var a := VoxelBuffer.new()
	var b := VoxelBuffer.new()
	a.create(16,16,16)
	b.create(16,16,16)
	var tested := 0
	for i in p.land.size():
		if p.distance[i]!=4 or Plan.point(i).x>=0:
			continue
		var pos := Plan.point(i)
		var origin := Vector3i(int(pos.x*2),floori(p.heights[i]*2),int(pos.y*2))
		graph.generate_block(a,origin,0)
		var channel := VoxelBuffer.CHANNEL_SDF
		var sdf := a.get_voxel_f(0,0,0,channel)
		assert(sdf<=0 and a.get_voxel_f(0,1,0,channel)>=0)
		var bytes := a.get_channel_as_byte_array(channel)
		graph.generate_block(a,-origin,0)
		graph.generate_block(a,origin,0)
		assert(bytes==a.get_channel_as_byte_array(channel))
		graph.generate_block(b,origin-Vector3i(15,0,0),0)
		assert(b.get_voxel_f(15,0,0,channel)==sdf)
		for lod in range(1,5):
			graph.generate_block(b,origin,lod)
			assert(b.get_voxel_f(0,0,0,channel)<=0)
		tested += 1
		if tested==64:
			break
	assert(tested==64)
	print("PLAN TEST PASS")
