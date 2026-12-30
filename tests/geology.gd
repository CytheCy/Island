extends SceneTree
const Geo = preload("../island/geology.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args:
		unit()
		quit()
		return
	for j in int(args[1]):
		if args.size()>2 and args[2]=="old":
			var old := preload("../island/plan.gd").new()
			assert(old.generate(int(args[0])+j))
			print("PLAN ",JSON.stringify([old.info,old.plan_ms,old.draw_ms,old.settings]))
			old.chart.save_png("res://benchmarks/geo/old-%d.png"%old.key)
			var raw := FileAccess.open("res://benchmarks/geo/old-%d.rf"%old.key,FileAccess.WRITE)
			raw.store_buffer(old.heights.to_byte_array())
			raw.close()
			continue
		var p := Geo.new()
		assert(p.generate(int(args[0])+j))
		assert(p.info.area>=4500000 and p.info.area<=5500000 and p.info.main>=.97*p.info.area)
		assert(p.info.summit.y>=101 and p.info.summit.y<=206 and p.info.margin>=96)
		for c in p.harbors:
			assert(p.query(c.water).depth>=4 and p.query(c.shore).height>=2)
		print("GEO ",JSON.stringify([p.info,p.route.size(),p.timings,p.draw_ms,p.visibility(p.info.summit)]))
		var path := "res://benchmarks/geo/%d"%p.key
		p.chart.save_png(path+".png")
		var file := FileAccess.open(path+".bin",FileAccess.WRITE)
		for layer: PackedFloat32Array in [p.heights,p.grade,p.soil,p.distance]:
			file.store_buffer(layer.to_byte_array())
		for layer: PackedByteArray in [p.land,p.mountain,p.valley,p.ridge]:
			file.store_buffer(layer)
		file.close()
	quit()


func unit() -> void:
	var old := preload("../island/plan.gd").new()
	assert(old.generate(155))
	var p := Geo.new()
	assert(p.generate(155))
	assert(p.land==old.land and p.harbors==old.harbors and p.route.size()>1)
	var regen := Geo.new()
	regen.reuse = p
	assert(regen.generate(155,p.settings))
	print("Reused coast ms ",regen.plan_ms+regen.draw_ms)
	assert(p.heights==regen.heights and p.chart.get_data()==regen.chart.get_data() and p.info==regen.info)
	var other := Geo.new()
	other.geo_seed = -5
	assert(other.generate(155))
	assert(p.land==other.land and p.heights!=other.heights and p.harbors==other.harbors)
	var replay := Geo.new()
	replay.coast_seed = 155
	replay.geo_seed = -5
	assert(replay.generate(777,other.settings) and replay.heights==other.heights)
	var stopped := Geo.new()
	stopped.cancelled = true
	assert(not stopped.generate(155))
	for value in [0.,1.]:
		var extreme := Geo.new()
		var settings := p.settings.duplicate()
		for i in range(7,16):
			settings[i] = value
		assert(extreme.generate(155,settings))
		assert(extreme.info.summit.y<=206 and extreme.info.summit.y>101 and extreme.land==old.land)
	assert(p.chart.get_data()==p.render().get_data() and p.render(5).get_data()!=p.chart.get_data())
	assert(p.query(Vector2(2048,0)).is_empty())
	for label: String in p.views:
		var site: Vector3 = p.views[label]
		var q := p.query(Vector2(site.x,site.z))
		assert(absf(q.height+1-site.y)<.001 and q.soil>0)
		assert(absf(q.slope-q.normal.angle_to(Vector3.UP))<.0001)
		if label=="Ridge":
			assert(q.ridge>.1)
		if label=="Valley":
			assert(q.valley>.1)
	for i in p.land.size():
		if p.distance[i]<=44:
			assert(p.heights[i]==old.heights[i])
		if p.land[i]:
			assert(p.heights[i]>0 and p.heights[i]<=205 and absf(p.heights[i+1]-p.heights[i])<40)
	var graph := preload("../island/field.gd").new().island(p)
	var a := VoxelBuffer.new()
	var b := VoxelBuffer.new()
	a.create(16,16,16)
	b.create(16,16,16)
	var start := Time.get_ticks_usec()
	for i in 256:
		var site := p.route[i%p.route.size()]
		var origin := Vector3i(site*2)-Vector3i(0,8,0)
		graph.generate_block(a,origin,0)
	print("LOD0 blocks/s ",256e6/(Time.get_ticks_usec()-start))
	for site in p.route:
		var origin := Vector3i(site*2)-Vector3i(0,8,0)
		graph.generate_block(a,origin,0)
		var sdf := VoxelBuffer.CHANNEL_SDF
		assert(a.get_voxel_f(0,0,0,sdf)<0 and a.get_voxel_f(0,15,0,sdf)>0)
		graph.generate_block(b,origin-Vector3i(15,0,0),0)
		for y in 16:
			assert(a.get_voxel_f(0,y,0,sdf)==b.get_voxel_f(15,y,0,sdf))
		for level in range(1,6):
			graph.generate_block(b,origin,level)
			assert(b.get_voxel_f(0,0,0,sdf)<0)
	profile_grids(p)
	check_columns(graph,p)
	print("GEOLOGY TEST PASS")


func profile_grids(p: Geo) -> void:
	var start := Time.get_ticks_usec()
	var fine := preload("../island/field.gd").refine(p.heights,p.distance)
	print("4 m refinement us ",Time.get_ticks_usec()-start)
	for step: int in [16,8,4]:
		var grid := fine if step==4 else p.heights
		var stride := 2 if step==16 else 1
		var side := 1024 if step==4 else 512
		var n := 0
		var easy := 0
		start = Time.get_ticks_usec()
		for z in range(stride,side-stride,stride):
			for x in range(stride,side-stride,stride):
				var i := z*side+x
				if grid[i]<=0:
					continue
				n += 1
				var grad := Vector2(grid[i+stride]-grid[i-stride],grid[i+side*stride]-grid[i-side*stride])/(2.*step)
				easy += int(atan(grad.length())<deg_to_rad(8))
		print("GRID ",step," m us ",Time.get_ticks_usec()-start," km2 ",n*step*step*.000001," easy ",100.*easy/n)
	for i in p.land.size():
		var j := (i>>9)*2048+(i%512)*2
		assert(fine[j]==p.heights[i])
		if absf(p.distance[i])<44:
			assert(absf(fine[j+1]-(p.heights[i]+p.heights[i+1])*.5)<.0001)


func check_columns(graph: VoxelGeneratorGraph, p: Geo) -> void:
	var materials := {}
	var undercuts := 0
	var data := VoxelBuffer.new()
	data.create(16,64,16)
	var sites := [p.info.cliff,p.views.Meadow,p.info.summit,p.views.Rock,p.views.Country,p.views.Valley]
	sites.append_array(p.sites)
	for i in p.land.size():
		if p.distance[i]==4 and p.grade[i]>.46 and p.grade[i]<.61:
			sites.append(p.site_at(i))
			break
	# Probe columns across a bluff, from 0 to 31.5 m above sea level.
	for x in range(-3,4):
		for z in range(-3,4):
			sites.append(p.info.cliff+Vector3(x*8,0,z*8))
	for site: Vector3 in sites:
		var origin := Vector3i(site*2)-Vector3i(8,44,8)
		if site.distance_to(p.info.cliff)<40:
			origin.y = 0
		graph.generate_block(data,origin,0)
		for x in 16:
			for z in 16:
				var air := false
				for y in 64:
					if data.get_voxel_f(x,y,z,VoxelBuffer.CHANNEL_SDF)>=0:
						air = true
						continue
					if air:
						undercuts += 1
						air = false
					var id := data.get_voxel(x,y,z,VoxelBuffer.CHANNEL_INDICES)&15
					materials[id] = true
	print("COLUMN materials ",materials.keys()," undercuts ",undercuts)
	for id in [1,2,3,4,5,6,7,8]:
		assert(materials.has(id))
	assert(undercuts>0)
