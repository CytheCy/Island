extends SceneTree
const Hydro = preload("../island/hydrology.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for j in int(args[1]):
		var p := Hydro.new()
		var mem := OS.get_static_memory_usage()
		assert(p.generate(int(args[0])+j))
		var stats := assess(p)
		stats.memory = (OS.get_static_memory_usage()-mem)/1048576.
		stats.preview_ms = p.plan_ms+p.draw_ms
		stats.merge(p.timings)
		print("SURVEY ",JSON.stringify(stats))
		var path := "res://benchmarks/hydro/%d"%p.key
		p.chart.save_png(path+".png")
		var f := FileAccess.open(path+".bin",FileAccess.WRITE)
		for layer: PackedFloat32Array in [p.heights,p.soil,p.distance,p.fresh_distance,p.stream_distance]:
			f.store_buffer(layer.to_byte_array())
		for layer: PackedByteArray in [p.land,p.wetland,p.moisture]:
			f.store_buffer(layer)
		f.close()
	quit()


func assess(p: Hydro) -> Dictionary:
	var invalid := 0
	var permanent := 0
	var length := 0.
	var moisture := 0.
	var wet := 0
	var end_area := 0
	var total := 0
	var gaps := 0
	var uphill := 0
	var lakes := 0
	var mouths := 0
	for i in p.cells:
		var k := p.receiver[i]
		if p.heights[k]>p.heights[i] or absi(k-i) not in [0,1,511,512,513]:
			invalid += 1
		if k==i or not p.land[k]:
			end_area += p.catchment[i]
		elif p.catchment[k]<=p.catchment[i] or p.watershed[k]!=p.watershed[i]:
			invalid += 1
		moisture += p.moisture[i]/255.
		wet += int(p.wetland[i]>=128 and p.basin[i]<0)
	assert(end_area==p.cells.size())
	for pond in p.ponds:
		assert(pond.depth>0 and pond.level<pond.spill and pond.level>0 and p.watershed[pond.overflow]!=pond.id)
		lakes += int(pond.type=="lake")
	for stream in p.streams:
		length += stream.length
		permanent += int(stream.wet)
		mouths += int(not p.land[stream.end])
		if stream.has("join"):
			if p.channel[stream.end]!=stream.join or not p.streams[stream.join-1].wet:
				invalid += 1
		elif p.land[stream.end] and p.basin[stream.end]<0 and (stream.wet or p.receiver[stream.end]!=stream.end):
			invalid += 1
		var last := INF
		for i: int in stream.cells:
			var k := p.receiver[i]
			if not stream.wet or not p.land[k]:
				continue
			for j in 4:
				var pos := p.point(i).lerp(p.point(k),j*.25)
				var s := p.water.sample(pos)
				total += 1
				if not s.body_id:
					gaps += 1
				elif s.water_surface>last+.025:
					uphill += 1
				last = s.water_surface
	return {"seed":p.key,"land":p.info.area,"main":p.info.main,"summit":p.info.summit.y-1,
		"closed":p.closed,"watersheds":p.closed+p.outlets,"permanent":permanent,"seasonal":p.streams.size()-permanent,
		"ponds":p.ponds.size(),"lakes":lakes,"water_m2":p.water.area,"wet_pct":100.*wet/p.cells.size(),
		"cascade_steps":p.water.cascades,"moisture_mean":moisture/p.cells.size(),"length_m":length,
		"invalid":invalid,"harbors":p.harbors.size(),"screened":p.usable_harbors.count(1),
		"samples":total,"gaps":gaps,"rises":uphill,"mouths":mouths}
