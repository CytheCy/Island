extends RefCounted
const Forms = preload("forms.gd")
const EDGE := 8
const GRID := 4
const Character = preload("../../island/character.gd")
var plan: Character
var domain: int
var field := FastNoiseLite.new()
var cache := {}


func _init(world: RefCounted) -> void:
	plan = world.plan
	domain = world.derive("rocks",plan.geo_seed)
	field.seed = domain
	field.frequency = 1.
	field.fractal_octaves = 2


static func address(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/EDGE),floori(p.z/EDGE))


func trim(center: Vector2i, radius: int) -> void:
	for k: Vector2i in cache.keys():
		if maxi(abs(k.x-center.x),abs(k.y-center.y))>radius+2:
			cache.erase(k)


func _talus(p: Vector2, h: float) -> float:
	# A source scarp within one to three plan samples, with a gentler
	# receiving apron here. A concave toe can collect stones on either side.
	var rise := 0.
	for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		var i: int = plan.index(p+dir*16.)
		rise = maxf(rise,(plan.heights[i]-h)*plan.grade[i])
	return smoothstep(4.,13.,rise)


# V5 rocks only need these fields of the accepted character plan. The
# candidate bounds leave a 32 m rim for gradient and curvature stencils.
# Avoid building drainage, land-use and water dictionaries for each slot.
func _site(p: Vector2) -> Dictionary:
	var i := plan.index(p)
	var harbor := 0.
	for c: Dictionary in plan.harbors:
		harbor = maxf(harbor,c.score*(1.-p.distance_to(c.water)/128.))
	return {"height":plan.heights[i],"harbor":harbor,"slope":atan(plan.gradient(i).length()),
		"distance":plan.distance[i],"exposure":plan.exposure[i]/255.,
		"stream_distance":plan.stream_distance[i],"regional_hardness":plan.district[i]/255.,
		"rock":plan.grade[i],"soil":plan.soil[i],"curvature":plan.curvature(i),
		"erosion":plan.erosion[i],"agriculture":plan.access.farm[i]/255.,
		"settlement":plan.access.settlement[i]/255.,"sediment":plan.sediment[i]/255.,
		"moisture":plan.moisture[i]/255.}


func candidates(cell: Vector2i) -> Array:
	if cache.has(cell):
		return cache[cell]
	var result := []
	cache[cell] = result
	var rng := RandomNumberGenerator.new()
	for i in GRID*GRID:
		var slot := cell*GRID+Vector2i(i%GRID,i>>2)
		rng.seed = hash(Vector3i(slot.x,domain,slot.y))
		var p := (Vector2(slot)+Vector2(rng.randf(),rng.randf()))*2.
		if maxf(absf(p.x),absf(p.y))>2016.:
			continue
		var rank := rng.randf()
		var patch := field.get_noise_2dv(p*.021)+.68*field.get_noise_2dv(p*.108)
		var cluster := .11+.89*smoothstep(-.18,.62,patch)
		if rank>.67*cluster:
			continue
		var s := _site(p)
		if s.height< -3. or s.harbor>.39 or s.slope>.94:
			continue
		var shore: float = (1.-smoothstep(4.,38.,s.distance))*(.2+.8*s.exposure)
		var bank := 1.-smoothstep(0.,18.,s.stream_distance)
		var hard: float = s.regional_hardness
		var slab := smoothstep(.44,.87,s.rock+.16*hard-.04*s.soil)
		var debris := _talus(p,s.height)*clampf(.71+3.*s.curvature+.18*hard+.03*absf(s.erosion),.3,1.)
		var ease := 1.-.88*maxf(s.agriculture,s.settlement)
		var chance: float = (.018+.24*slab+.36*debris+.17*shore+.12*bank+.05*s.sediment)*ease
		if rank>chance*cluster:
			continue
		var length := .42+pow(rng.randf(),2.3)*(1.1+1.55*slab+.95*hard+1.2*debris)
		if rng.randf()<.048 and s.agriculture<.48 and s.settlement<.48:
			length = rng.randf_range(3.,8.4)
		elif bank>.4 or s.height<0:
			length *= .74
		var family := rng.randi_range(0,8)
		if length>4.5:
			family = 9
		elif debris>.28:
			family = [2,4,5,10,10][rng.randi_range(0,4)]
		elif shore>.32 or bank>.35:
			family = [0,1,3,6,6][rng.randi_range(0,4)]
		elif rng.randf()>hard:
			family = [0,1,3,7][rng.randi_range(0,3)]
		var key := family*Forms.VARIANTS+rng.randi_range(0,Forms.VARIANTS-1)
		result.append({"id":slot,"p":p,"height":s.height,"length":length,"key":key,
			"angle":rng.randf()*TAU,"sink":rng.randf_range(.012,.084)+(.09 if family==7 else 0.),
			"hard":hard,"moist":s.moisture,"shore":shore,"talus":debris,"rank":rank/chance/cluster})
	return result


func clear_of_neighbors(cell: Vector2i, c: Dictionary) -> bool:
	# Larger claims win even if a neighbour subsequently loses support.
	# This keeps excavation and streaming order from spawning new objects.
	for z in range(-2,3):
		for x in range(-2,3):
			if (maxi(absi(x),absi(z))-1)*EDGE>.58*(8.4+c.length):
				continue
			for other: Dictionary in candidates(cell+Vector2i(x,z)):
				if other.length<c.length or (other.length==c.length and other.id<=c.id):
					continue
				if c.p.distance_to(other.p)<.58*(other.length+c.length):
					return false
	return true
