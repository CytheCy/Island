extends "hydrology.gd"
## Salish v4. Resolve every draw before running the legacy pipeline.
const LABELS := ["Elongation","Coastal complexity","Bays","Peninsulas","Cliffs","Beaches","Satellite islets",
	"Mountain height","Prominence","Toward coast","Ruggedness","Ridges","Valley width","Lowlands",
	"Rock exposure","Scarp steepness","Moisture","Streams","Retention","Wetlands","Erosion","Weathering",
	"Orientation","Asymmetry","Irregularity","Secondary hills","Rolling country","Agricultural soils",
	"Ponds","Lakes","Harbor shelter","Village sites","Rural sites","Regional contrast"]
const GROUPS := [[0,1,2,3,4,5,6,22,23,24,30],[7,8,9,10,11,12,13,14,15,25,26,27,31,32,33],[16,17,18,19,20,21,28,29]]
var character_seed: Variant
var traits: Array[float] = []
var district := PackedByteArray()
var access := preload("access.gd").new()
var description := ""


static func unit(domain: World, label: String, j := 0) -> float:
	return domain.derive(label,j)/4294967296.


static func resolve(seeds: Array, values: Array) -> Array[float]:
	var result: Array[float] = []
	if values.size() not in [0,LABELS.size()] or seeds.size()!=4:
		return []
	for s: Variant in seeds:
		if not s is int or s < -2147483648 or s>2147483647:
			return []
	var identity := World.new(seeds[3])
	var sea := unit(identity,"maritime")
	var crag := unit(identity,"resistance")
	var relief := unit(identity,"upland")
	var rain_bias := unit(identity,"climate")
	var open := .65*unit(identity,"country")+.35*(1.-relief)
	var supply := .6*rain_bias+.4*unit(identity,"storage")
	result.resize(LABELS.size())
	for group in GROUPS.size():
		var source := World.new(seeds[group])
		for j: int in GROUPS[group]:
			var value: Variant = values[j] if values else -1.
			if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value) or (value!=-1 and (value<0 or value>1)):
				return []
			if value!=-1:
				result[j] = float(value)
				continue
			var raw := unit(source,"trait",j)
			var tendency := raw
			match j:
				1,2,3,6,30: tendency = sea
				4,10,14,15: tendency = crag
				5,21: tendency = 1.-crag
				7,8,11,25: tendency = relief
				12,13,27,31,32: tendency = open
				16,17,20: tendency = rain_bias
				18,19,28: tendency = supply
			result[j] = raw if tendency==raw else clampf(.61*raw+.65*tendency-.13,0.,1.)
	return result


func generate(seed_value: int, overrides: Array = []) -> bool:
	if coast_seed==null:
		coast_seed = seed_value
	if geo_seed==null:
		geo_seed = seed_value
	if hydro_seed==null:
		hydro_seed = seed_value
	if character_seed==null:
		character_seed = seed_value
	traits = resolve([coast_seed,geo_seed,hydro_seed,character_seed],overrides)
	if not traits or seed_value < -2147483648 or seed_value>2147483647:
		error = "Invalid Salish v4 inputs"
		return false
	shape_controls = [traits[22],traits[23],traits[24],traits[30]]
	if reuse:
		for j: int in GROUPS[0]:
			if reuse.version!=4 or reuse.settings[j]!=traits[j]:
				reuse = null
				break
	if not super.generate(seed_value,traits.slice(0,22)):
		return false
	version = 4
	settings.append_array(traits.slice(22))
	info.character_seed = character_seed
	var start := Time.get_ticks_msec()
	var outside := false
	for h in heights:
		outside = outside or not is_finite(h) or h<=-96 or h>=224
	if usable_harbors.find(1)<0 or outside:
		error = "No safe landing or relief outside bounds"
		return false
	route.clear()
	_approach()
	access.build(self)
	if cancelled:
		return false
	description = _describe()
	timings.access = Time.get_ticks_msec()-start
	plan_ms += timings.access
	start = Time.get_ticks_msec()
	chart = render()
	draw_ms = Time.get_ticks_msec()-start
	return not cancelled


func _describe() -> String:
	var scores := {"Maritime":(traits[1]+traits[2]+traits[3])/3.,"Mountainous":traits[7],
		"Rugged":(traits[10]+traits[14])*.5,"Pastoral":(traits[13]+traits[27])*.5,
		"Woodland":traits[16]*(1.-traits[14]*.5),"Dry coast":1.-traits[16],
		"Island chain":info.components/12.,"Marshland":minf(1.,access.wet/1600.),
		"Lake country":1.1 if ponds and ponds[0].type=="lake" else 0.}
	var names := scores.keys()
	names.sort_custom(func(a: String,b: String) -> bool: return scores[a]>scores[b])
	return ("Balanced" if scores[names[0]]<.64 else str(names[0]))+" · "+str(names[1])


func _layout() -> void:
	super._layout()
	var regional := World.new(geo_seed)
	warp.frequency = .00125+.002*unit(regional,"warp")
	grain.frequency = .0032+.0048*unit(regional,"flutes")
	var field := FastNoiseLite.new()
	field.seed = regional.derive("province")
	field.frequency = .00054+.00062*unit(regional,"scale")
	field.fractal_octaves = 2
	district.resize(SIZE)
	for i in SIZE:
		if land[i]:
			district[i] = roundi(255*clampf(.5+field.get_noise_2dv(point(i))*(.36+traits[33]),0.,1.))


	regional_field = district
	regional_inputs = traits


func _passable(i: int, limit: float) -> bool:
	return basin[i]<0 and (limit>=.78 or (grade[i]<.68 and not channel[i]))


func _weather() -> void:
	super._weather()
	for i in SIZE:
		if land[i]==1 and distance[i]>44:
			var soft := (1.-district[i]/255.)*(1.-grade[i])
			soil[i] += soft*traits[27]*2.4


func _approach() -> void:
	# Defer until the water and final heights are known.
	if version==4:
		super._approach()


func _climate(domain: World) -> void:
	super._climate(domain)
	for i in cells:
		var aspect := gradient(i).y
		rain[i] = clampi(rain[i]+roundi(42*clampf(aspect,-.7,.7)+(.5-district[i]/255.)*42),8,255)


func _route() -> bool:
	if timings.has("erosion"):
		return super._route()
	# Filter sub-metre kinks only for the initial erosion supply graph.
	var raw := heights
	heights = raw.duplicate()
	for i in cells:
		if distance[i]>52:
			heights[i] += clampf(curvature(i)*10.,-.45,.45)
	var ok := super._route()
	heights = raw
	return ok


func _ground() -> void:
	super._ground()
	var best := 0
	for i in cells:
		var flat := 1.-smoothstep(.055,.29,gradient(i).length())
		var pocket := maxf(valley[i]/255.,1.-smoothstep(10.,36.,heights[i]))
		var damp := moisture[i]/255.+pocket*.12+pow(traits[19],1.8)*.30
		var saturation := flat*smoothstep(.71,1.08,damp)*smoothstep(24.,64.,distance[i])
		wetland[i] = maxi(wetland[i],roundi(255*saturation))
		if wetland[i]>best and basin[i]<0:
			best = wetland[i]
			views.Wetland = site_at(i)


func _retain() -> void:
	super._retain()
	var limit := roundi(traits[28]*7.)
	while ponds.size()>limit:
		var removed: Dictionary = ponds.pop_back()
		for i: int in removed.cells:
			basin[i] = -1
	for j in range(ponds.size()-1,-1,-1):
		if ponds[j].cells.size()>=156:
			for i: int in ponds[j].cells:
				basin[i] = -1
			ponds.remove_at(j)
	if traits[29]<.70 or traits[18]+traits[16]<.99:
		return
	var ranked: Array[Vector2i] = []
	for i in cells:
		if receiver[i]==i and distance[i]>145 and catchment[i]>=125 and rain[i]>=86:
			ranked.append(Vector2i(-catchment[i],i))
	ranked.sort()
	for pair: Vector2i in ranked.slice(0,14):
		var lake := _spill(pair.y)
		if lake:
			for j in range(ponds.size()-1,-1,-1):
				if ponds[j].id in lake.cells or lake.id in ponds[j].cells:
					for i: int in ponds[j].cells:
						basin[i] = -1
					ponds.remove_at(j)
			for i: int in lake.cells:
				basin[i] = lake.id
			ponds.push_front(lake)
			break


# Grow across internal saddles in order of height. Stop at the first escape
# to lower ground or the coastal apron. Re-flood below the supply-limited level.
func _spill(low: int) -> Dictionary:
	var frontier: Array[Vector2] = [Vector2(-heights[low],low)]
	var seen := {low:true}
	var spill := heights[low]
	var saddle := low
	var exit := low
	var escaped := false
	while frontier and seen.size()<2100:
		var entry: Vector2 = frontier.pop_back()
		var i := int(entry.y)
		if heights[i]>=spill:
			spill = heights[i]
			saddle = i
		if heights[i]<heights[low] or (distance[i]<64 and watershed[i]!=low):
			exit = i
			escaped = true
			break
		for d: int in D8:
			var k := i+d
			if not seen.has(k):
				seen[k] = true
				var next := Vector2(-heights[k],k)
				frontier.insert(frontier.bsearch(next),next)
	var supply := minf(.98,.32+.44*traits[18]+.36*rain[low]/255.)
	var depth := minf(spill-heights[low]-.22,4.+5.*traits[29])*supply
	if not escaped or depth<1.:
		return {}
	var level := heights[low]+depth
	var extent := PackedInt32Array([low])
	seen = {low:true}
	var head := 0
	var drainage := 0
	while head<extent.size():
		var i := extent[head]
		head += 1
		if receiver[i]==i:
			drainage += catchment[i]
		for d: int in D8:
			var k := i+d
			if heights[k]<level and not seen.has(k):
				seen[k] = true
				extent.append(k)
	if extent.size()<157 or extent.size()>781 or drainage<extent.size()*1.6:
		return {}
	return {"id":low,"level":level,"depth":depth,"spill":spill,"saddle":saddle,"overflow":exit,"cells":extent,"type":"lake"}


func query(p: Vector2) -> Dictionary:
	var r := super.query(p)
	if r and version==4:
		var i := index(p)
		r.regional_hardness = district[i]/255.
		r.access = access.reach[i]
		r.agriculture = access.farm[i]/255.
		r.settlement = access.settlement[i]/255.
	return r


func render(mode := 0) -> Image:
	if version<4:
		return null
	var image := super.render(mode if mode<14 else 0)
	if mode in [0,5] or mode>=14:
		for i in cells:
			var c := image.get_pixel(i%N,i>>9)
			if mode in [0,5]:
				if not channel[i] and basin[i]<0 and distance[i]>12:
					var grad := gradient(i)
					var shade := clampf(.96+.36*grad.x-.11*grad.y,.78,1.16)
					c = c.lerp(Color("517f69"),moisture[i]*.00082)*shade
			elif mode==14:
				c = Color("74b29a").lerp(Color("ad694c"),district[i]/255.)
			elif mode==21:
				c = [Color("4e3841"),Color("a5de85"),Color("4db9b0"),Color("eba659"),Color("8475d2")][access.reach[i]]
			elif mode==17:
				if not channel[i] and basin[i]<0:
					c = c.darkened(.5)
			else:
				var v: float = 0.
				match mode:
					15: v = heights[i]/200.
					16: v = gradient(i).length()
					18: v = grade[i]
					19: v = access.farm[i]/255.
					20: v = access.settlement[i]/255.
					22: v = 1.-smoothstep(0.,130.,distance[i])
				c = Color("46384b").lerp(Color("ffdb83"),clampf(v,0.,1.))
			image.set_pixel(i%N,i>>9,c)
	return image


var branches := 0


func _select() -> void:
	super._select()
	if traits[17]<.36:
		return
	# Trace one independent tributary per wet stem to its first shared cell.
	var candidates := {}
	for i in cells:
		if channel[i] or basin[i]>=0 or catchment[i]<14 or distance[i]<80:
			continue
		var sink := watershed[i]
		var trunk := channel[sink]
		if not trunk and basin[sink]<0:
			continue
		var path := PackedInt32Array()
		var k := i
		var length := 0.
		while land[k] and not channel[k] and basin[k]<0 and receiver[k]!=k:
			path.append(k)
			length += point(k).distance_to(point(receiver[k]))
			k = receiver[k]
		var join := channel[k]
		if join and streams[join-1].wet and path.size()>=7 and length>candidates.get(join,{}).get("length",0.):
			candidates[join] = {"cells":path,"end":k,"length":length,"wet":true,"spring":false,"join":join}
	for branch: Dictionary in candidates.values():
		branches += 1
		streams.append(branch)
		for i: int in branch.cells:
			channel[i] = streams.size()
