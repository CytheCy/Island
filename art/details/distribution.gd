extends RefCounted
## One job owns its arrays and RNG. No scene or voxel access on the pool.
const C = preload("catalog.gd")
const EDGE := 8
const SIDE := 24
var cell: Vector2i
var candidates: Array[Dictionary] = []
var requested := 0
var submitted := 0
var finished := 0
var elapsed := 0
var task := -1
var stale := false
var cursor := 0
var blocks := {}


static func address(p: Vector2) -> Vector2i:
	return Vector2i((p/EDGE).floor())


static func stream_seed(domain: int, slot: Vector2i, kind: int) -> int:
	return hash(Vector4i(domain & 0x7fffffff,slot.x,slot.y,kind)) ^ domain


func generate(domain: int, density: float, plan: RefCounted = null) -> void:
	var start := Time.get_ticks_usec()
	var noise := FastNoiseLite.new()
	noise.seed = domain & 0x7fffffff
	noise.frequency = 1.
	noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	var sites := {}
	for i in SIDE*SIDE:
		var slot := cell*SIDE+Vector2i(i%SIDE,i/SIDE)
		rng.seed = stream_seed(domain,slot,-1)
		var p := jitter(slot,rng)
		var region := noise.get_noise_2dv(p*.021)
		var patch := noise.get_noise_2dv(p*.135)
		var cluster := noise.get_noise_2dv(p*.67)
		var mass := smoothstep(-.42,.47,region*.53+patch*.79+cluster*.61)
		var rank := rng.randf()/(.058+mass*1.27)
		if rank>density:
			continue
		var site := {}
		var ceiling := 1.
		if plan:
			var region_key := Vector2i((p*.5).floor())
			if not sites.has(region_key):
				sites[region_key] = plan.query(Vector2(region_key)*2.+Vector2.ONE)
			site = sites[region_key]
			if site.is_empty() or site.height< -16.:
				continue
			if site.distance>52 or site.height>10:
				ceiling = .72 if site.cliff>.45 or site.height>54 else .17
				if margin(site):
					ceiling = .29
				if rank>density*ceiling:
					continue
		candidates.append({"p":p,"site":site,"ceiling":ceiling,"slot":slot,"rank":rank,"roll":rng.randf(),"mass":mass,
			"curve":noise.get_noise_2dv(p*.072),"patch":patch})
	# A full cell keeps the same best-ranked candidates across quality tiers.
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.rank<b.rank)
	finished = Time.get_ticks_usec()
	elapsed = finished-start


static func margin(site: Dictionary) -> bool:
	return site.get("streambed",false) or site.get("fresh_distance",INF)<9. or site.get("seasonal",false)


static func choose(c: Dictionary, site: Dictionary, material: int, y: float, up: float, water: float) -> Vector2:
	# Return catalog index and acceptance threshold. Negative denotes exclusion.
	if up<.72 or water>.065 or material<=0:
		return Vector2(-1,0)
	var roll: float = c.roll
	var grade: float = site.cliff
	var damp: float = site.get("moisture",.47)
	var hard: float = site.get("regional_hardness",.5)
	var bank := margin(site)
	if water>0:
		return Vector2(C.FLAT if roll<.53 else C.PEBBLE,.24)
	if y<5. and site.distance<52 and material in [5,6,7]:
		var shelter: float = clampf(.62-site.exposure*.5+site.harbor,0.,1.)
		var line := 1.-smoothstep(.06,.29+.24*shelter,absf(y-1.22-.68*c.curve))
		var gravel := clampf((.58 if material==6 else .08)+grade*.39+.29*c.patch,0.,1.)
		var amount := .085+.67*gravel+line*(.4+shelter*.35)
		if y>1.52 and y<3.4 and roll<.078:
			return Vector2(C.DRIFT if roll<.032 else C.DUFF,.16+amount)
		if roll>.997:
			return Vector2(C.GLASS,amount*.5)
		if roll<(.18+line*.49+shelter*.19)*(1.-.64*gravel):
			return Vector2(C.SHELL if roll<.113 else (C.WORN if roll<.21 else C.CHIP),amount)
		return Vector2(C.FLAT if roll>.76 else (C.GRAVEL if roll>.57 else C.PEBBLE),amount)
	if bank or site.get("wetland",0.)>.48:
		var kind := C.MOSS if roll<.19 else (C.TWIG if roll<.27 else (C.DUFF if roll<.41 else C.SOIL))
		if bank and roll>.38:
			kind = C.GRAVEL if roll<.58 else (C.FLAT if roll>.85 else C.PEBBLE)
		return Vector2(kind,.29 if bank else .125)
	var scree := smoothstep(.0,.042,site.get("curvature",0.))
	var exposure := grade*.6+hard*.14+(1.-up)*.7+smoothstep(53.,153.,y)*.25
	if material>=6 or exposure>.58:
		var amount := .117+.25*exposure+.34*scree
		var kind := C.ANGULAR if roll<.4 else (C.EMBEDDED if roll<.6 else (C.SHARD if roll<.86 else C.GRAVEL))
		return Vector2(kind,amount)
	var kind := C.EMBEDDED if roll<.26 else (C.GRAVEL if roll<.44 else (C.SOIL if roll<.69 else C.DUFF))
	if roll>.88:
		kind = C.MOSS if damp>.51 else C.TWIG
	return Vector2(kind,(.027+.049*exposure if material==1 else .103)*(.35+c.mass))

static func jitter(slot: Vector2i, rng: RandomNumberGenerator) -> Vector2:
	var offset := Vector2(rng.randf(),rng.randf())*.76+Vector2(.12,.12)
	return (Vector2(slot)+offset)*(EDGE/float(SIDE))


# Test across cell borders, even when the other cell is absent. Reserve
# additional room against high-priority neighbours for the longest pieces.
static func clearance(c: Dictionary, domain: int, length: float) -> bool:
	var rng := RandomNumberGenerator.new()
	for z in range(-1,2):
		for x in range(-1,2):
			if not x and not z:
				continue
			var slot: Vector2i = c.slot+Vector2i(x,z)
			rng.seed = stream_seed(domain,slot,-1)
			var p := jitter(slot,rng)
			if p.distance_to(c.p)<length*.45+.045 and rng.randf()<.46:
				return false
	return true
