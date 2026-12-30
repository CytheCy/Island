extends RefCounted

const World = preload("../production/world.gd")
const Shape = preload("shape.gd")
const N := 512
const SIZE := N*N
const STEP := 8
const DIR := [-1,1,-N,N]
const SETTINGS := ["Elongation","Complexity","Bays","Peninsulas","Ruggedness","Beaches","Islets"]
var version := 1
var shape_controls: Array = []
var settings: Array = []
var key: int
var info := {}
var land := PackedByteArray()
var distance := PackedFloat32Array()
var heights := PackedFloat32Array()
var exposure := PackedByteArray()
var grade := PackedFloat32Array()
var harbors: Array[Dictionary] = []
var sites: Array[Vector3] = []
var chart: Image
var error := ""
var cancelled := false
var plan_ms := 0
var draw_ms := 0


func generate(seed_value: int, overrides: Array = []) -> bool:
	var start := Time.get_ticks_msec()
	var world := World.new(seed_value)
	key = seed_value
	if overrides.size()!=0 and overrides.size()!=7:
		error = "Expected seven tendencies"
		return false
	settings = []
	for j in 7:
		var value: Variant = overrides[j] if overrides else -1.
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value) or (value!=-1 and (value<0 or value>1)):
			error = "Invalid tendency"
			return false
		settings.append(world.derive("shape",-1-j)/4294967296. if value==-1 else float(value))
	for attempt in 64:
		if cancelled:
			return false
		# Ease competing silhouette tendencies only after repeated rejection.
		var effective := settings.duplicate()
		var relax := smoothstep(5.,24.,float(attempt))
		for j in [0,1,2,3,6]:
			effective[j] = lerpf(settings[j],.28,relax)
		var shape := Shape.new()
		shape.controls = shape_controls
		var target := 4700000.+world.derive("coastline",-1)%600001
		if not shape.compose(world.derive("shape",attempt),effective,target):
			continue
		land = shape.raster(effective,world.derive("coastline",attempt),world.derive("rocks",attempt))
		if cancelled:
			return false
		info = {"seed":key,"attempt":attempt,"effective":effective,"angle":shape.angle,"scale":shape.factor,"center":shape.center}
		_clean_shore()
		if not _validate():
			continue
		if cancelled:
			return false
		_relief(world)
		if cancelled:
			return false
		_sites()
		if harbors.is_empty() or sites.is_empty():
			continue
		info.harbors = harbors.size()
		plan_ms = Time.get_ticks_msec()-start
		if version==1:
			chart = render()
		draw_ms = Time.get_ticks_msec()-start-plan_ms
		error = ""
		return not cancelled
	error = "No valid island in 64 attempts. Try another seed."
	return false


# Remove isolated pixels and terminate one-cell-wide spurs and cuts.
func _clean_shore() -> void:
	var source := land
	land = source.duplicate()
	for i in range(N+1,SIZE-N-1):
		var sum := source[i-1]+source[i+1]+source[i-N]+source[i+N]
		if sum==source[i]*4:
			continue
		sum += source[i-N-1]+source[i-N+1]+source[i+N-1]+source[i+N+1]
		if sum<=2 or sum>=6:
			land[i] = int(sum>=6)


# Label four-connected land, then flood exterior water. Interior holes are rejected.
func _flood(start: int, before: int, after: int) -> PackedInt32Array:
	var queue := PackedInt32Array([start])
	land[start] = after
	var head := 0
	while head<queue.size():
		var i := queue[head]
		head += 1
		for d: int in DIR:
			var k := i+d
			if k>=0 and k<SIZE and land[k]==before and absi(k%N-i%N)<=1:
				land[k] = after
				queue.append(k)
	return queue


func _validate(filled := false) -> bool:
	var largest := PackedInt32Array()
	var total := 0
	var components := 0
	var i := land.find(1)
	while i!=-1:
		var part := _flood(i,1,2)
		if part.size()<12:
			for k in part:
				land[k] = 0
		else:
			total += part.size()
			components += 1
			if part.size()>largest.size():
				largest = part
		i = land.find(1,i+1)
	if total*64<4500000 or total*64>5500000 or largest.size()<.97*total or components>12:
		return false
	var low := Vector2i(N,N)
	var high := Vector2i.ZERO
	for k in largest:
		land[k] = 1
	if _flood(0,0,3).size()+total<SIZE:
		# Fill tiny hollows. Reject cuts that would create an inland sea.
		if filled or land.count(0)>32:
			return false
		for k in SIZE:
			land[k] = int(land[k]!=3)
		return _validate(true)
	var edges := 0
	distance.resize(SIZE)
	distance.fill(4096.)
	for k in SIZE:
		if land[k]==3:
			land[k] = 0
			continue
		var p := Vector2i(k%N,k>>9)
		low = low.min(p)
		high = high.max(p)
		for d: int in DIR:
			if land[k+d] in [0,3]:
				distance[k] = 4
				distance[k+d] = 4
				edges += 1
	info.margin = 8*mini(mini(low.x,low.y),N-maxi(high.x,high.y))-4
	if info.margin<96 or total*64>5500000:
		return false
	info.area = total*64
	info.main = largest.size()*64
	info.satellites = info.area-info.main
	info.components = components
	info.width = (high.x-low.x+1)*8
	info.length = (high.y-low.y+1)*8
	info.coast = edges*8
	# Two chamfer sweeps with axial and diagonal steps.
	for k in range(N+1,SIZE-N-1):
		distance[k] = minf(distance[k],minf(minf(distance[k-1],distance[k-N])+8,minf(distance[k-N-1],distance[k-N+1])+11.314))
	for k in range(SIZE-N-2,N,-1):
		distance[k] = minf(distance[k],minf(minf(distance[k+1],distance[k+N])+8,minf(distance[k+N-1],distance[k+N+1])+11.314))
	# Reject significant lobes joined by less than ~24 m of dry ground.
	var core := PackedByteArray()
	core.resize(SIZE)
	for k in largest:
		if distance[k]>12:
			core[k] = 1
	var original := land
	land = core
	core.clear()
	var count := land.count(1)
	var connected := 0
	i = land.find(1)
	while i!=-1:
		connected = maxi(connected,_flood(i,1,0).size())
		i = land.find(1,i+1)
	land = original
	return connected>=count*.995


func _relief(world: World) -> void:
	heights.resize(SIZE)
	grade.resize(SIZE)
	exposure.resize(SIZE)
	var hills := FastNoiseLite.new()
	hills.seed = world.derive("elevation")
	hills.frequency = .0017
	hills.fractal_octaves = 3
	var rock := FastNoiseLite.new()
	rock.seed = world.derive("geology")
	rock.frequency = .003
	var bias := float(settings[4])*.38-float(settings[5])*.4
	for i in SIZE:
		var x := (i%N-256)*8.
		var z := ((i>>9)-256)*8.
		var d := distance[i]
		if not land[i]:
			d = -d
			distance[i] = d
		var w := 0.
		if absf(d)<260:
			for offset in [-23,23,-11776,11776,8208,-8208,8176,-8176]:
				var k: int = i+offset
				if k<0 or k>=SIZE or absi(k%N-i%N)>24 or not land[k]:
					w += .125
		elif d<0:
			w = 1.
		exposure[i] = roundi(255*w)
		var r := rock.get_noise_2d(x,z)
		var g := smoothstep(-.32,.55,r+bias+(w-.5)*.16)
		if shape_controls and absf(d)<260:
			var shelter := (1.-w)*float(shape_controls[3])
			g = smoothstep(.02,1.,g+.23*(w-.5)-.36*shelter)
		grade[i] = g
		var slope := .105+.22*g+.95*g*g*g
		if d>0:
			var h := hills.get_noise_2d(x,z)
			var rolling := 25.+(h+.65)*49.+r*9.
			heights[i] = lerpf((26.+g*18.)*tanh(d*slope/(26.+g*18.)),maxf(12,rolling),smoothstep(24,340,d))
		else:
			heights[i] = -(18.+g*12.)*tanh(-d*slope/(18.+g*12.))+smoothstep(60,470,-d)*(-41.+r*8.)


	if shape_controls:
		# Short signed-distance stencil takes the corners off contour steps.
		var source := heights
		heights = source.duplicate()
		for i in range(N+1,SIZE-N-1):
			if absf(distance[i])<56:
				var mean := (source[i-1]+source[i+1]+source[i-N]+source[i+N])*.25
				heights[i] = lerpf(source[i],mean,.58)
	# Round the chamfer ridges without changing the land classification.
	var raw := heights
	heights = raw.duplicate()
	for i in range(N+1,SIZE-N-1):
		var h := raw[i]*.5+(raw[i-1]+raw[i+1]+raw[i-N]+raw[i+N])*.125
		heights[i] = maxf(.1,h) if land[i] else minf(-.1,h)


static func point(i: int) -> Vector2:
	return Vector2(i%N-256,(i>>9)-256)*8


static func index(p: Vector2) -> int:
	return clampi(roundi(p.y/8)+256,0,511)*N+clampi(roundi(p.x/8)+256,0,511)


func _sites() -> void:
	harbors.clear()
	sites.clear()
	var original := land
	land = PackedByteArray()
	land.resize(SIZE)
	for i in SIZE:
		if heights[i]<-2.5 and distance[i]<-20:
			land[i] = 1
	_flood(0,1,2)
	var access := land
	land = original
	var bays: Array[Vector2] = []
	var candidates: Array[Dictionary] = []
	var summit := 0
	var cliff := 0
	for i in SIZE:
		if land[i]!=1:
			continue
		if heights[i]>heights[summit]:
			summit = i
		if distance[i]<28 and heights[i]>heights[cliff]:
			cliff = i
		if distance[i]<20 or distance[i]>36 or grade[i]>.54 or heights[i]<2:
			continue
		var p := point(i)
		var normal := Vector2(distance[i-1]-distance[i+1],distance[i-N]-distance[i+N]).normalized()
		var water := p+normal*104
		var k := index(water)
		if access[k]!=2 or distance[k]>-44 or distance[index(p-normal*48)]<48:
			continue
		var shelter := 0
		for j in 16:
			var ray := Vector2.from_angle(j*PI/8)
			if land[index(water+ray*160)] or land[index(water+ray*320)]:
				shelter += 1
		if shelter<9:
			continue
		var separate := true
		for b in bays:
			if water.distance_to(b)<360:
				separate = false
		if separate:
			bays.append(water)
		if grade[i]>.4 or heights[k]>-4 or distance[index(p+normal*56)]>-12:
			continue
		var safe := true
		for d: int in DIR:
			if absf(heights[i+d]-heights[i])>2.6 or heights[i+d]<1.:
				safe = false
		if safe:
			candidates.append({"water":water,"depth":-heights[k],"radius":-distance[k],"shore":p,
				"score":shelter/16.-grade[i]*.24,"shelter":shelter})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.score>b.score)
	for c in candidates:
		var separate := true
		for other in harbors:
			if c.water.distance_to(other.water)<300:
				separate = false
		if separate:
			harbors.append(c)
			var p: Vector2 = c.shore
			sites.append(Vector3(p.x,heights[index(p)]+1,p.y))
	info.bays = bays.size()
	info.summit = Vector3(point(summit).x,heights[summit]+1,point(summit).y)
	info.cliff = Vector3(point(cliff).x,heights[cliff]+1,point(cliff).y)


func query(p: Vector2) -> Dictionary:
	if not Rect2(-2048,-2048,4096,4096).has_point(p):
		return {}
	var i := index(p)
	var suitability := 0.
	for c in harbors:
		suitability = maxf(suitability,c.score*(1.-p.distance_to(c.water)/128.))
	return {"component":land[i],"ocean":not land[i],"distance":distance[i],"inland":maxf(distance[i],0),
		"height":heights[i],"depth":maxf(0,-heights[i]),"exposure":exposure[i]/255.,
		"beach":1.-grade[i],"cliff":grade[i],"harbor":suitability,"region":(i%N>>5)+(i>>14)*16}


func render(mode := 0) -> Image:
	var image := Image.create_empty(N,N,false,Image.FORMAT_RGB8)
	var deep := Color("154460")
	var shelf := Color("64b8b2")
	var meadow := Color("afc779")
	var ridge := Color("416e57")
	var sand := Color("f6dfa5")
	var stone := Color("928575")
	for i in SIZE:
		var h := heights[i]
		var c := shelf.lerp(deep,smoothstep(0,64,-h))
		if land[i]:
			c = meadow.lerp(ridge,smoothstep(6,82,h))
			if version>=2:
				c = c.lerp(stone,grade[i]*.84).lerp(Color("f4dfb0"),smoothstep(86,192,h))
				if mode==5 and (floor(h/10)!=floor(heights[i+1]/10) or floor(h/10)!=floor(heights[i+N]/10)):
					c *= .68
			if distance[i]<13:
				c = sand.lerp(stone,grade[i])
			c *= clampf(1.+(heights[i+1]+heights[i+N]-heights[i-1]-heights[i-N])*.034,.56,1.32)
		elif distance[i]>-6:
			c = Color("b6ede0")
		match mode:
			1: c = deep.lerp(sand,.5+distance[i]/800.)
			2: c = deep.lerp(sand,exposure[i]/255.)
			3: c = [deep,meadow,sand][land[i]]
			4: c = c.lightened(.42) if i%32==0 or (i>>9)%32==0 else c
		image.set_pixel(i%N,i>>9,c)
	return image
