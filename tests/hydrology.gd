extends SceneTree
const Hydro = preload("../island/hydrology.gd")
const Geo = preload("../island/geology.gd")


func _initialize() -> void:
	var p := Hydro.new()
	assert(p.generate(158))
	var previous := Geo.new()
	assert(previous.generate(158))
	assert(p.land==previous.land and p.harbors==previous.harbors and p.info.summit==previous.info.summit)
	assert(p.soil!=previous.soil and p.water.deposit.count(0.)<1048576)
	for i in p.cells:
		assert(absf(p.heights[i]-previous.heights[i])<=1.101)
		if p.distance[i]<=44:
			assert(p.heights[i]==previous.heights[i])
	var regen := Hydro.new()
	regen.reuse = p
	assert(regen.generate(158,p.settings))
	assert(regen.info==p.info and regen.heights==p.heights and regen.receiver==p.receiver)
	assert(regen.water.quads==p.water.quads and p.chart.get_data()==regen.render().get_data())
	assert(p.render(5).get_data()!=p.render(6).get_data())
	p.compact()
	print("Packed history bytes ",p.archive.size())
	assert(not p.water and not p.catchment.size())
	p.expand()
	assert(p.water.quads==regen.water.quads and p.catchment==regen.catchment)
	var dry := Hydro.new()
	dry.hydro_seed = 417
	dry.reuse = p
	var settings := p.settings.duplicate()
	settings[16] = 0.
	settings[18] = 0.
	assert(dry.generate(158,settings))
	assert(dry.land==p.land and dry.mountain==p.mountain and dry.rain!=p.rain and not dry.ponds)
	assert(dry.info.geo_seed==p.info.geo_seed and dry.info.coast_seed==p.info.coast_seed)
	assert(p.query(Vector2(2048,0)).is_empty())
	assert(p.ponds and p.streams)
	for pond in p.ponds:
		var q := p.query(p.point(pond.id))
		assert(pond.spill>pond.level and absf(q.water_surface-pond.level)<.001 and q.water_depth>0.)
	for stream in p.streams:
		var last := INF
		for i: int in stream.cells:
			assert(p.heights[i]>=p.heights[p.receiver[i]])
			if stream.wet:
				var q := p.query(p.point(i))
				assert(q.water_depth>0 and q.water_surface<=last+.001)
				last = q.water_surface
	var stop := Hydro.new()
	stop.cancelled = true
	assert(not stop.generate(158))
	var ref: WeakRef = weakref(regen)
	regen = null
	assert(not ref.get_ref())
	print("HYDROLOGY PASS")
	quit()
