extends "geology.gd"
## Salish v3. The 8 m drainage graph is immutable after preview.
const WATER := ["Moisture","Stream prevalence","Retention","Wetlands","Erosion","Weathering"]
const D8 := [-1,1,-512,512,-513,-511,511,513]
var hydro_seed: Variant
var cells := PackedInt32Array()
var receiver := PackedInt32Array()
var catchment := PackedInt32Array()
var watershed := PackedInt32Array()
var rain := PackedByteArray()
var moisture := PackedByteArray()
var wetland := PackedByteArray()
var sediment := PackedByteArray()
var erosion := PackedFloat32Array()
var channel := PackedInt32Array()
var basin := PackedInt32Array()
var fresh_distance := PackedFloat32Array()
var stream_distance := PackedFloat32Array()
var streams: Array[Dictionary] = []
var ponds: Array[Dictionary] = []
var closed := 0
var outlets := 0
var usable_harbors := PackedByteArray()
var water := preload("water_grid.gd").new()


func generate(seed_value: int, overrides: Array = []) -> bool:
	if overrides.size() not in [0,22]:
		error = "Expected 22 tendencies"
		return false
	if hydro_seed==null:
		hydro_seed = seed_value
	var domain := World.new(hydro_seed)
	var values := []
	for j in 6:
		var v: Variant = overrides[j+16] if overrides else -1.
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(v) or (v!=-1 and (v<0 or v>1)):
			error = "Invalid water tendency"
			return false
		values.append(domain.derive(["moisture","streams","retention","wetlands","erosion","weathering"][j])/4294967296. if v==-1 else float(v))
	if not super.generate(seed_value,overrides.slice(0,16)):
		return false
	version = 3
	info.hydro_seed = hydro_seed
	settings.append_array(values)
	var start := Time.get_ticks_msec()
	for i in SIZE:
		if land[i]:
			cells.append(i)
	for a: PackedInt32Array in [receiver,catchment,watershed,basin,channel]:
		a.resize(SIZE)
	for a: PackedByteArray in [rain,moisture,wetland,sediment]:
		a.resize(SIZE)
	erosion.resize(SIZE)
	_climate(domain)
	var clock := Time.get_ticks_msec()
	timings.climate = clock-start
	if not _route() or cancelled:
		return false
	timings.drainage = Time.get_ticks_msec()-clock
	clock = Time.get_ticks_msec()
	_erode(domain)
	timings.erosion = Time.get_ticks_msec()-clock
	clock = Time.get_ticks_msec()
	if not _route() or cancelled:
		return false
	timings.drainage += Time.get_ticks_msec()-clock
	clock = Time.get_ticks_msec()
	_retain()
	timings.basins = Time.get_ticks_msec()-clock
	clock = Time.get_ticks_msec()
	_select()
	timings.streams = Time.get_ticks_msec()-clock
	if cancelled:
		return false
	clock = Time.get_ticks_msec()
	_ground()
	timings.moisture = Time.get_ticks_msec()-clock
	clock = Time.get_ticks_msec()
	water.build(self)
	timings.water = Time.get_ticks_msec()-clock
	for i in cells:
		if fresh_distance[i]<=16 or stream_distance[i]<=16:
			grade[i] = minf(grade[i],.56)
	for c in harbors:
		var i := index(c.shore)
		var ok := gradient(i).length()<.42 and flood(i)<.6 and stream_distance[i]>8
		usable_harbors.append(int(ok))
	for label: String in water.sights:
		views[label] = water.sights[label]+Vector3.UP
	plan_ms += Time.get_ticks_msec()-start
	clock = Time.get_ticks_msec()
	chart = render()
	draw_ms = Time.get_ticks_msec()-clock
	return not cancelled


func _climate(domain: World) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = domain.derive("moisture",1)
	noise.frequency = .0016
	for i in cells:
		var p := point(i)
		var shadow := clampf((heights[i]-heights[i-20])/360.,-.12,.08)
		rain[i] = roundi(255*clampf(.19+.55*settings[16]+shadow+.21*noise.get_noise_2dv(p)+valley[i]*.00032,.07,.96))


# Kahn order accumulates tributaries before their parent. Equal flats use lower IDs.
func _route() -> bool:
	var incoming := PackedByteArray()
	incoming.resize(SIZE)
	catchment.fill(0)
	for i in cells:
		var best := 0.
		var dest := i
		for d: int in D8:
			var drop := heights[i]-heights[i+d]
			if absi(d)!=1 and absi(d)!=512:
				drop *= .70710678
			if drop>best or (best==0 and drop==0 and i+d<dest):
				best = drop
				dest = i+d
		receiver[i] = dest
		catchment[i] = 1
		if dest!=i and land[dest]:
			incoming[dest] += 1
	var order := PackedInt32Array()
	for i in cells:
		if not incoming[i]:
			order.append(i)
	var j := 0
	while j<order.size():
		var i := order[j]
		j += 1
		var k := receiver[i]
		if k!=i and land[k]:
			catchment[k] += catchment[i]
			incoming[k] -= 1
			if not incoming[k]:
				order.append(k)
	if j!=cells.size():
		error = "Cyclic drainage"
		return false
	closed = 0
	outlets = 0
	order.reverse()
	for i in order:
		var k := receiver[i]
		if k==i or not land[k]:
			watershed[i] = i
			if k==i:
				closed += 1
			else:
				outlets += 1
		else:
			watershed[i] = watershed[k]
	return true


func _erode(domain: World) -> void:
	var rock := FastNoiseLite.new()
	rock.seed = domain.derive("erosion",1)
	rock.frequency = .009
	for i in cells:
		if distance[i]<=44 or land[i]!=1 or heights[i]>=info.summit.y-2:
			continue
		var p := point(i)
		var strength := (.82+.29*rock.get_noise_2dv(p))*(1.-.68*grade[i])*smoothstep(44,88,distance[i])
		var slope := gradient(i).length()
		var flow := log(float(catchment[i]))*rain[i]/255.
		var wash: float = flow*(.067-.39*minf(.55,slope))*settings[20]
		var relax: float = clampf(curvature(i)*4.,-.64,.64)*settings[21]
		erosion[i] = clampf((wash+relax)*strength,maxf(-1.1,.1-heights[i]),.62)
	for i in cells:
		heights[i] += erosion[i]


# Lowest boundary saddle of each local catchment. No basin merging.
func _retain() -> void:
	basin.fill(-1)
	var spills := PackedFloat32Array()
	spills.resize(SIZE)
	spills.fill(INF)
	var exits := PackedInt32Array()
	exits.resize(SIZE)
	for i in cells:
		var w := watershed[i]
		if receiver[w]!=w or catchment[w]<36 or distance[w]<64 or heights[i]>=spills[w]:
			continue
		for d: int in D8:
			if watershed[i+d]!=w:
				var saddle := maxf(heights[i],heights[i+d])
				if saddle<spills[w]:
					spills[w] = saddle
					exits[w] = i+d
	var candidates: Array[Vector2] = []
	for i in cells:
		if not is_finite(spills[i]):
			continue
		var supply: float = rain[i]/255.*(.75+.25*minf(1.,soil[i]/3.))+.42*settings[18]
		var depth := minf(spills[i]-heights[i]-.18,3.4)*minf(.97,supply)
		if supply>.51 and depth>.36:
			candidates.append(Vector2(depth*sqrt(catchment[i])*supply,i))
	candidates.sort()
	candidates.reverse()
	var area := 0
	for item in candidates:
		if ponds.size()>=clampi(roundi(6*settings[18]+settings[16]-.45),0,6):
			break
		var i := int(item.y)
		var level := heights[i]+minf(spills[i]-heights[i]-.18,3.4)*minf(.97,rain[i]/255.*(.75+.25*minf(1.,soil[i]/3.))+.42*settings[18])
		var extent := PackedInt32Array([i])
		basin[i] = i
		var j := 0
		while j<extent.size():
			var k := extent[j]
			j += 1
			for d: int in D8:
				if watershed[k+d]==i and basin[k+d]<0 and heights[k+d]<level:
					basin[k+d] = i
					extent.append(k+d)
		if extent.size()<4 or area+extent.size()>420:
			for k in extent:
				basin[k] = -1
			continue
		area += extent.size()
		ponds.append({"id":i,"level":level,"depth":level-heights[i],"spill":spills[i],"overflow":exits[i],"cells":extent,
			"type":"lake" if extent.size()>155 else ("pool" if level-heights[i]<.65 else "pond")})


func _select() -> void:
	var sources := {}
	var best := {}
	for i in cells:
		var w := watershed[i]
		if catchment[w]<100 or distance[i]<76 or basin[i]>=0 or land[i]!=1:
			continue
		var runoff := rain[i]/255.*(1.+.28*grade[i]-.04*soil[i])
		if catchment[i]*runoff<21.-13.*settings[17]:
			continue
		var score := distance[i]+heights[i]*2.
		if score>best.get(w,0.):
			best[w] = score
			sources[w] = i
	var ranked: Array[Vector2] = []
	for w: int in sources:
		var through := receiver[w]!=w or basin[w]>=0
		ranked.append(Vector2(sqrt(catchment[w])*rain[w]*(1. if through else .46),w))
	ranked.sort()
	ranked.reverse()
	var permanent := 0
	for entry in ranked:
		if streams.size()>=roundi(2.+7.*settings[17]+3.*settings[16]):
			break
		var w := int(entry.y)
		var i: int = sources[w]
		var path := PackedInt32Array()
		var length := 0.
		while land[i] and basin[i]<0:
			path.append(i)
			if i==receiver[i]:
				break
			length += point(i).distance_to(point(receiver[i]))
			i = receiver[i]
		if path.size()<11:
			continue
		var wet := (not land[i] or basin[i]>=0) and permanent<mini(3,roundi(3.*settings[16]+settings[17]-.57)) and entry.x>2450
		if wet:
			permanent += 1
		streams.append({"cells":path,"end":i,"length":length,"wet":wet,"spring":wet and gradient(path[0]).length()>.16 and rain[path[0]]>108})
		for k in path:
			channel[k] = streams.size()


func _distances(fresh: bool) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	result.resize(SIZE)
	result.fill(INF)
	var queue := PackedInt32Array()
	for i in cells:
		if (fresh and basin[i]>=0) or (channel[i] and (not fresh or streams[channel[i]-1].wet)):
			result[i] = 0.
			queue.append(i)
	var j := 0
	while j<queue.size():
		var i := queue[j]
		j += 1
		for d: int in DIR:
			if land[i+d] and result[i+d]>result[i]+8.:
				result[i+d] = result[i]+8.
				queue.append(i+d)
	return result


func _ground() -> void:
	stream_distance = _distances(false)
	fresh_distance = _distances(true)
	var high := 0.
	for i in cells:
		var flat := 1.-smoothstep(.035,.31,gradient(i).length())
		var flow := minf(1.,log(float(catchment[i]))*.18)
		var near := maxf(0.,1.-fresh_distance[i]/64.)
		var damp := rain[i]/255.*.74+.24*flow+.25*near+.08*flat-.12*grade[i]
		moisture[i] = roundi(255*clampf(damp,0.,1.))
		var pooling: float = flat*(.55+.24*settings[19]+.13*flow+.13*near+.09*(1.-smoothstep(12,60,heights[i])))
		var wet := smoothstep(.42,.94,damp*pooling)
		wetland[i] = roundi(255*wet)
		var fill := clampf(flow*flat*.7+near*.22+erosion[i]+.13*wet,0.,1.)
		sediment[i] = roundi(255*fill)
		if distance[i]>44:
			soil[i] = maxf(.06,soil[i]+fill*1.4+minf(0,erosion[i]))
		if wet>high and basin[i]<0 and fresh_distance[i]>=8:
			high = wet
			views.Wetland = site_at(i)


func flood(i: int) -> float:
	return maxf(wetland[i]/255.,maxf(0.,1.-fresh_distance[i]/24.))


func query(p: Vector2) -> Dictionary:
	var r := super.query(p)
	if not r or version<3:
		return r
	var i := index(p)
	var m := moisture[i]/255.
	var risk := flood(i)
	var suitable := (1.-risk)*(.63+.37*(1.-absf(m-.55)*2.))
	r.agriculture *= suitable
	r.merge({"flow_direction":(point(receiver[i])-point(i)).normalized() if land[i] else Vector2.ZERO,
		"flow_area":catchment[i]*64,"watershed":watershed[i],"fresh_distance":fresh_distance[i],
		"ocean_distance":maxf(0,distance[i]),"moisture":m,"wetland":wetland[i]/255.,
		"stream_distance":stream_distance[i],"seasonal":channel[i]>0 and not streams[channel[i]-1].wet,
		"flood":risk,"sediment":sediment[i]/255.,"erosion":erosion[i],"farm_moisture":suitable,
		"settlement":r.lowland*(1.-risk)*smoothstep(8,32,stream_distance[i])})
	r.merge(water.sample(p))
	return r


func render(mode := 0) -> Image:
	if version<3:
		return null
	var image := super.render(mode)
	for i in cells:
		var c := image.get_pixel(i%N,i>>9)
		if mode>=6:
			if mode==6:
				c = Color.from_hsv(fmod(watershed[i]*.618,1.),.55,.84)
			elif mode==7:
				c = Color.from_hsv((point(receiver[i])-point(i)).angle()/TAU+.5,.7,.88) if receiver[i]!=i else Color.BLACK
			else:
				var value: float = [log(float(catchment[i]))*.15,moisture[i]/255.,wetland[i]/255.,flood(i),sediment[i]/255.,absf(erosion[i])][mode-8]
				c = Color("453c46").lerp(Color("86e8d7"),minf(1.,value))
		elif mode in [0,5]:
			c = c.lerp(Color("478878"),wetland[i]/310.)
			if channel[i]:
				c = Color("135878") if streams[channel[i]-1].wet else Color("927459")
				if not land[receiver[i]]:
					c = Color("ffcc65")
			if basin[i]>=0:
				c = Color("258bad")
		image.set_pixel(i%N,i>>9,c)
	return image


# Only inactive browser entries may be compacted. The UI joins the worker first.
const MAPS := ["cells","receiver","catchment","watershed","rain","moisture","wetland",
	"sediment","erosion","channel","basin","fresh_distance","stream_distance"]
var archive := PackedByteArray()
var archive_bytes := 0


func compact() -> void:
	if archive.size():
		return
	var layers := []
	for name: String in MAPS:
		layers.append(get(name))
		set(name, type_convert([],typeof(get(name))))
	var raw := var_to_bytes(layers)
	archive_bytes = raw.size()
	archive = raw.compress(FileAccess.COMPRESSION_ZSTD)
	water = null


func expand() -> void:
	if archive.is_empty():
		return
	var layers: Array = bytes_to_var(archive.decompress(archive_bytes,FileAccess.COMPRESSION_ZSTD))
	for j in MAPS.size():
		set(MAPS[j],layers[j])
	archive.clear()
	water = preload("water_grid.gd").new()
	water.build(self)
