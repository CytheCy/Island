extends "plan.gd"
## Salish v2. All coordinates and lengths below are in world meters.
const CONTROLS := ["Elevation","Prominence","Toward coast","Ruggedness","Ridges","Valley openness","Lowlands","Exposed rock","Coastal steepness"]
var reuse: RefCounted
var coast_seed: Variant
var geo_seed: Variant
var ridge := PackedByteArray()
var valley := PackedByteArray()
var mountain := PackedByteArray()
var soil := PackedFloat32Array()
var route := PackedVector3Array()
var views := {}
var timings := {}
var axis: Vector2
var center: Vector2
var rng := RandomNumberGenerator.new()
var belts: Array[Transform2D] = []
var regional_inputs: Array[float] = []
var regional_field := PackedByteArray()
var knobs: Array[float] = []
var warp := FastNoiseLite.new()
var grain := FastNoiseLite.new()


func generate(seed_value: int, overrides: Array = []) -> bool:
	version = 2
	if coast_seed==null:
		coast_seed = seed_value
	if geo_seed==null:
		geo_seed = seed_value
	if overrides.size() not in [0,16]:
		error = "Expected sixteen tendencies"
		return false
	var geo := World.new(geo_seed)
	for j in 9:
		var v: Variant = overrides[j+7] if overrides else -1.
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(v) or (v!=-1 and (v<0 or v>1)):
			error = "Invalid geological tendency"
			return false
		knobs.append(geo.derive("geology",j+1)/4294967296. if v==-1 else float(v))
	var start := Time.get_ticks_msec()
	if reuse and reuse.coast_seed==coast_seed:
		# Rebuild only the coastal grade and profile. The accepted mask is immutable.
		settings = reuse.settings.slice(0,7)
		land = reuse.land
		distance = reuse.distance.duplicate()
		for i in SIZE:
			distance[i] = absf(distance[i])
		_relief(World.new(coast_seed))
		info = reuse.info.duplicate()
		harbors = reuse.harbors
		sites = reuse.sites
		reuse = null
		plan_ms = Time.get_ticks_msec()-start
	elif not super.generate(coast_seed,overrides.slice(0,7)):
		return false
	reuse = null
	timings.coast = plan_ms
	key = seed_value
	settings.append_array(knobs)
	info.merge({"coast_seed":coast_seed,"geo_seed":geo_seed,"seed":key},true)
	rng.seed = geo.derive("geology")
	warp.seed = geo.derive("elevation")
	warp.frequency = .0024
	warp.fractal_octaves = 2
	grain.seed = geo.derive("rocks")
	grain.frequency = .006
	grain.fractal_octaves = 3
	_layout()
	if cancelled or not _uplift():
		return false
	timings.relief = Time.get_ticks_msec()-start-plan_ms
	_weather()
	if cancelled:
		return false
	_approach()
	_scenery()
	plan_ms = Time.get_ticks_msec()-start
	timings.weather_access = plan_ms-timings.coast-timings.relief
	chart = render()
	draw_ms = Time.get_ticks_msec()-start-plan_ms
	return not cancelled


func _layout() -> void:
	# Choose a shoulder with the desired ocean setback from the principal core.
	var candidates := PackedInt32Array()
	var deepest := 0
	for i in SIZE:
		if land[i]==1 and distance[i]>distance[deepest]:
			deepest = i
	var setback := lerpf(distance[deepest]*.9,168.,knobs[2])
	for i in SIZE:
		if land[i]==1 and absf(distance[i]-setback)<58:
			candidates.append(i)
	center = point(candidates[rng.randi()%candidates.size()] if candidates else deepest)
	axis = Vector2.from_angle(info.angle+rng.randf_range(-1.2,1.2))
	info.strike = axis.angle()
	info.anchor = center
	# Local transforms map irregular parallel and splayed folds into unit ellipses.
	for j in 3+roundi(6*knobs[4]):
		var offset := axis*rng.randf_range(-980,980)+axis.orthogonal()*rng.randf_range(-790,790)
		if j%2==1:
			for trial in 64:
				var k := rng.randi()%SIZE
				if distance[k]>140 and land[k]==1:
					offset = point(k)-center
					break
		var direction := axis.rotated(rng.randf_range(-.62,.62))
		belts.append(Transform2D(direction*rng.randf_range(230,680),
			direction.orthogonal()*rng.randf_range(76,245),center+offset).affine_inverse())


func _uplift(reverse := false) -> bool:
	var state := rng.state
	for layer: PackedByteArray in [ridge,valley,mountain]:
		layer.resize(SIZE)
	var target := 103.+82.*knobs[0]+17.*smoothstep(.97,1.,knobs[0])
	var length := rng.randf_range(325,680)
	var width := rng.randf_range(176,314)
	if regional_inputs:
		target = 78.+122.*knobs[0]
		length *= .74+.54*knobs[1]
		width *= 1.18-.43*knobs[1]
	var bias := rng.randf_range(-.38,.38)
	var shoulder := rng.randf_range(.28,.98)
	var crown := rng.randf_range(1.,1.75)
	var sign_side := -1. if rng.randf()<.5 else 1.
	if reverse:
		sign_side *= -1
	var valley_cells := 0
	var peak := 0
	var base := heights
	heights = base.duplicate()
	for i in SIZE:
		if i%8192==0 and cancelled:
			return false
		var d := distance[i]
		if d<=44 or land[i]!=1:
			continue
		var p := point(i)
		var delta := p-center
		var u := delta.dot(axis)
		var v := delta.dot(axis.orthogonal())
		var bend := warp.get_noise_2d(u,v)
		var cross := warp.get_noise_2d(v+600,u)
		var a := u+68.*cross
		var b := v+94.*bend+46.*sin(u*.006)
		var x := a/length
		var y := b/width
		y /= 1.+bias*tanh(y*3.)
		var mass := exp(-pow(x*x+y*y,crown))
		var twin := Vector2((x-.79)*1.9,(y+.32)*1.35)
		mass = maxf(mass,shoulder*exp(-twin.length_squared()))
		var trough := (b-sign_side*(width*1.56+u*.16))/(75.+210.*knobs[5])
		var hollow := exp(-trough*trough)*exp(-.00000056*a*a)
		var fold := 0.
		var warped := p+axis*cross*52.+axis.orthogonal()*bend*76.
		for belt in belts:
			var r := (belt*warped).length_squared()
			if r<4.:
				fold = maxf(fold,exp(-r)-.0183)
		fold *= 1.-hollow*.87
		var flutes := grain.get_noise_2d(a*.55,b*1.23)
		var scarp := grain.get_noise_2d(a*1.26,b*1.8)
		var country := 30.-13.*knobs[6]+19.*bend+9.*cross
		var spur := fold*(41.+36.*knobs[4])
		var hard := 0.
		var fertile := 0.
		if regional_inputs:
			hard = regional_field[i]/255.
			fertile = (1.-hard)*(.35*regional_inputs[27]+.35*regional_inputs[32]+.3*regional_inputs[31])
			spur *= .38+1.12*regional_inputs[25]
			country = 32.-17.*knobs[6]+(19.*bend+9.*cross)*(.35+regional_inputs[26])+7.*(hard-.5)
		var high := mass*(target-20.)+spur*(1.-mass)*.78
		var relief := country+high*(.78+.3*knobs[1])
		relief = lerpf(relief,12.+cross*7.+.012*absf(a),hollow*.92)
		var rugged := (.51+.49*knobs[3])*(.57+mass*.09+fold*.48+grade[i]*.6)*(1.-hollow*.8)
		if regional_inputs:
			var bench := (1.-mass)*(1.-fold)*fertile
			relief = lerpf(relief,12.+6.*cross+minf(d*.016,9.),bench)
			rugged *= (.37+1.12*hard)*(1.-bench*.8)
		relief += rugged*(30.*flutes+6.*scarp-6.*exp(-absf(scarp)*12.))
		if regional_inputs:
			# Soft lower envelope avoids clipped horizontal valley floors.
			relief = 4.+.5*(relief-4.+sqrt((relief-4.)*(relief-4.)+16.))
		var coast := smoothstep(44,lerpf(228.,114.,knobs[8]*grade[i]),d)
		heights[i] = lerpf(base[i],maxf(4.,relief),coast)
		mountain[i] = roundi(255*mass*coast)
		ridge[i] = roundi(255*maxf(fold,mass*exp(-y*y*3.))*coast)
		valley[i] = roundi(255*hollow*coast)
		valley_cells += int(valley[i]>96)
		if heights[i]>heights[peak]:
			peak = i
	# An offshore trough can miss the island entirely. Try the opposite flank.
	if valley_cells==0 and not reverse:
		rng.state = state
		heights = base
		return _uplift(true)
	if heights[peak]<=46.:
		error = "No principal upland"
		return false
	# Normalize only the upper relief. Leave coastal profiles and lowlands intact.
	var scale := (target-46.)/(heights[peak]-46.)
	for i in SIZE:
		if heights[i]>46. and land[i]==1 and distance[i]>44:
			heights[i] = 46.+(heights[i]-46.)*scale
	info.summit = site_at(peak)
	return true


func site_at(i: int) -> Vector3:
	var p := point(i)
	return Vector3(p.x,heights[i]+1,p.y)


func gradient(i: int) -> Vector2:
	return Vector2(heights[i+1]-heights[i-1],heights[i+N]-heights[i-N])/16.


func curvature(i: int) -> float:
	return (heights[i+1]+heights[i-1]+heights[i+N]+heights[i-N]-4.*heights[i])/64.


func _weather() -> void:
	soil.resize(SIZE)
	soil.fill(2.)
	for i in SIZE:
		if not land[i]:
			continue
		var slope := gradient(i).length()
		var cover := 3.8+valley[i]*.012-2.9*smoothstep(.1,.78,slope)
		var bare := .34*grade[i]+.41*knobs[7]+.36*smoothstep(.22,.85,slope)
		if regional_inputs:
			bare += (regional_field[i]/255.-.5)*.29
		bare += .19*smoothstep(55,145,heights[i])-.16*clampf(curvature(i)*12.,-1.,1.)
		var inland := smoothstep(14,82,distance[i])
		grade[i] = lerpf(grade[i],smoothstep(.31,.87,bare-cover*.025),inland)
		soil[i] = maxf(.06,cover*(1.-grade[i]*.99))


func _approach() -> void:
	var top: Vector3 = info.summit
	var peak := index(Vector2(top.x,top.z))
	var parents := PackedInt32Array()
	parents.resize(SIZE)
	for limit: float in ([.40,.5,.64,.78,1.] if regional_inputs else [.56,.78,1.]):
		parents.fill(-1)
		parents[peak] = peak
		var queue := PackedInt32Array([peak])
		var head := 0
		while head<queue.size():
			var i := queue[head]
			head += 1
			if heights[i]<32. and gradient(i).length()<.32:
				while i!=peak:
					route.append(site_at(i))
					i = parents[i]
				route.append(top)
				return
			for step: int in [-1,1,N,-N,N-1,N+1,-N-1,-N+1]:
				var k := i+step
				if regional_inputs and not _passable(k,limit):
					continue
				if parents[k]<0 and distance[k]>16 and absf(heights[k]-heights[i])<=8*limit and gradient(k).length()<limit:
					parents[k] = i
					queue.append(k)


func _passable(_i: int, _limit: float) -> bool:
	return true


func visibility(site: Vector3) -> Dictionary:
	var ocean := 0
	var land_samples := 0
	for j in 32:
		var ray := Vector2.from_angle(TAU*j/32)
		var horizon := -INF
		for r in range(16,1025,16):
			var k := index(Vector2(site.x,site.z)+ray*r)
			var rise := (maxf(0,heights[k])-site.y-.65)/r
			if rise>horizon:
				horizon = rise
				if land[k]:
					land_samples += 1
				else:
					ocean += 1
	return {"sea":ocean,"land":land_samples}


func _scenery() -> void:
	var scores := {}
	for i in range(0,SIZE,3):
		if land[i]!=1 or distance[i]<16:
			continue
		var s := gradient(i).length()
		if s>.52:
			continue
		var h := heights[i]
		var values := {"Ridge":ridge[i]*(1.-mountain[i]/255.)*h,"Valley":valley[i]*(1.-s),
			"Rock":grade[i]*s*h,"Bluff":h if distance[i]<40 else 0.,
			"Country":h*(1.-absf(s-.19)) if h<57 else 0.,
			"Meadow":soil[i]-s*12.-valley[i]*.016 if h<38 and distance[i]>96 else 0.}
		for label: String in values:
			if values[label]>scores.get(label,0.):
				scores[label] = values[label]
				views[label] = site_at(i)


func query(p: Vector2) -> Dictionary:
	var result := super.query(p)
	if result.is_empty():
		return result
	var i := index(p)
	var grad := Vector2.ZERO
	var curve := 0.
	if i>N and i<SIZE-N-1 and i%N not in [0,N-1]:
		grad = gradient(i)
		curve = curvature(i)
	var slope := atan(grad.length())
	var easy := (1.-smoothstep(.11,.55,slope)) if land[i] else 0.
	var low := easy*(1.-smoothstep(24,68,heights[i]))
	result.merge({"normal":Vector3(-grad.x,1,-grad.y).normalized(),"slope":slope,
		"curvature":curve,"roughness":absf(curve)*8.,"drainage":-grad.normalized(),
		"ridge":ridge[i]/255.,"valley":valley[i]/255.,"mountain":mountain[i]/255.,
		"rock":grade[i],"soil":soil[i],"traversability":easy,"lowland":low,
		"agriculture":low*smoothstep(.6,3.,soil[i])*smoothstep(10,80,distance[i]),
		"geology":["Ocean","Shore","Massif","Vale","Ridge","Country"][0 if not land[i] else
			(1 if distance[i]<48 else (2 if mountain[i]>96 else (3 if valley[i]>96 else (4 if ridge[i]>70 else 5))))]})
	return result


# Flood whole horizontal runs to reduce per-neighbor work on rejected silhouettes.
func _flood(start: int, before: int, after: int) -> PackedInt32Array:
	var todo := PackedInt32Array([start])
	var cells := PackedInt32Array()
	while todo.size():
		var i := todo[-1]
		todo.resize(todo.size()-1)
		if land[i]!=before:
			continue
		var end := (i|511)+1
		while i%N and land[i-1]==before:
			i -= 1
		var up := false
		var down := false
		while i<end and land[i]==before:
			land[i] = after
			cells.append(i)
			if i>=N:
				if not up and land[i-N]==before:
					todo.append(i-N)
				up = land[i-N]==before
			if i<SIZE-N:
				if not down and land[i+N]==before:
					todo.append(i+N)
				down = land[i+N]==before
			i += 1
	return cells
