extends "hydro_survey.gd"
const Island = preload("../island/character.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for j in int(args[1]):
		var compare := OS.get_environment("ROCK_SURVEY")=="1"
		var p := preload("../island/bedrock.gd").new() if compare else Island.new()
		var values := []
		var key := int(args[0])+j
		var group := args[2] if args.size()>2 else "default"
		if group=="extreme":
			values.resize(Island.LABELS.size())
			values.fill(-1.)
			match key%6:
				0: values.fill(0.)
				1: values.fill(1.)
				2:
					for i in values.size():
						values[i] = float(i%2)
				3:
					for i in [16,17,18,19,28,29]:
						values[i] = 1.
				4:
					for i in [7,10,12,13,14,27,30]:
						values[i] = 1.
				5:
					for i in [16,17,18,19,28,29]:
						values[i] = 0.
		if not p.generate(key,values):
			print("FAILED ",key," ",p.error)
			continue
		if group=="timing":
			print("TIME ",key," ",p.plan_ms," ",p.draw_ms," ",p.timings)
			var previous := "res://benchmarks/character/%d.png"%key
			if FileAccess.file_exists(previous):
				assert(p.chart.get_data()==Image.load_from_file(previous).get_data())
			if key in [845301,845310,845322,845339,845377,845395,845530,845571,845643]:
				example(p)
			continue
		var stats := assess(p)
		stats.group = group
		stats.preview_ms = p.plan_ms+p.draw_ms
		stats.plan_ms = p.plan_ms
		stats.coast_m = p.info.coast
		stats.merge(p.timings)
		stats.merge(p.info)
		stats.summit_x = p.info.summit.x
		stats.summit_z = p.info.summit.z
		stats.character = p.description
		stats.params = p.settings
		stats.villages = p.access.villages
		stats.terrace = Array(p.access.terraces).max()
		stats.farm_ha = p.access.arable*.0064
		stats.ascent = p.route.size()
		stats.route_class = p.access.routes.Summit["class"]
		stats.branches = p.branches
		stats.largest = 0
		for pond in p.ponds:
			stats.largest = maxi(stats.largest,pond.cells.size()*64)
		if compare:
			_compare(p,values,group)
			print("MATCH ",JSON.stringify(stats))
			continue
		print("SURVEY ",JSON.stringify(stats))
		var path := "res://benchmarks/character/%d"%key
		p.chart.save_png(path+".png")
		var f := FileAccess.open(path+".bin",FileAccess.WRITE)
		for layer: PackedFloat32Array in [p.heights,p.soil,p.distance,p.fresh_distance,p.stream_distance]:
			f.store_buffer(layer.to_byte_array())
		for layer: PackedByteArray in [p.land,p.wetland,p.moisture,p.ridge,p.valley,p.district,p.access.reach]:
			f.store_buffer(layer)
		f.close()
	quit()

func example(p: Island) -> void:
	var recipes := preload("../island/recipes.gd")
	var locks := []
	locks.resize(4+Island.LABELS.size())
	locks.fill(false)
	var r := recipes.make(p,"Salish %d"%p.key,locks,p.access.primary)
	var path := "res://docs/character/salish-%d.json"%p.key
	assert(recipes.save(r,path) and recipes.read(path).chart==r.chart)
	var candidates := []
	for j in p.harbors.size():
		var c := p.harbors[j]
		candidates.append([c.shore.x,c.shore.y,c.water.x,c.water.y,p.access.terraces[j],p.usable_harbors[j]])
	var sites := FileAccess.open("res://benchmarks/character/harbor-%d.json"%p.key,FileAccess.WRITE)
	sites.store_string(JSON.stringify(candidates))


func _compare(p: Island, values: Array, group: String) -> void:
	assert(p.version==5)
	var path := "res://benchmarks/character/%d"%p.key
	var data := PackedByteArray()
	for layer: PackedFloat32Array in [p.heights,p.soil,p.distance,p.fresh_distance,p.stream_distance]:
		data.append_array(layer.to_byte_array())
	for layer: PackedByteArray in [p.land,p.wetland,p.moisture,p.ridge,p.valley,p.district,p.access.reach]:
		data.append_array(layer)
	if group!="new" and FileAccess.file_exists(path+".bin"):
		assert(data==FileAccess.get_file_as_bytes(path+".bin"))
		assert(p.chart.get_data()==Image.load_from_file(path+".png").get_data())
	else:
		var old := Island.new()
		assert(old.generate(p.key,values))
		assert(old.heights==p.heights and old.chart.get_data()==p.chart.get_data())
		assert(old.water.quads==p.water.quads and old.receiver==p.receiver and old.route==p.route)
