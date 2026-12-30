extends RefCounted
const C = preload("catalog.gd")
const Distribution = preload("distribution.gd")
const World = preload("../../production/world.gd")
var terrain: Node
var ray: PhysicsRayQueryParameters3D


func _init(land: Node) -> void:
	terrain = land
	ray = PhysicsRayQueryParameters3D.create(Vector3.UP,Vector3.DOWN,1,[land.player.get_rid()])


func _hit(p: Vector3) -> Dictionary:
	ray.from = Vector3(p.x,p.y+20.,p.z)
	ray.to = Vector3(p.x,maxf(-.1,p.y-20.),p.z)
	return terrain.get_world_3d().direct_space_state.intersect_ray(ray)


func _material(point: Vector3, cache: Dictionary) -> int:
	# Cache native blocks only for the duration of this integration job.
	var v := Vector3i((point*2.).round())
	var queries: RefCounted = terrain.queries
	for offset in [1,0,-1,-2]:
		var sample := v+Vector3i.UP*int(offset)
		var origin := World.block(sample)*16
		if not cache.has(origin):
			if not queries.tool.is_area_editable(AABB(Vector3(origin),Vector3.ONE*16)):
				return 0
			cache[origin] = [queries._read(origin,false),queries._read(origin,true)]
		var pair: Array = cache[origin]
		var local := sample-origin
		if offset==1 and queries._sample(pair[1],local)[0]<-.12:
			return 0 # Below the original exposed surface.
		var current: Array = queries._sample(pair[0],local)
		if current[0]<0:
			return current[1] if offset<=0 else 0
	return 0


func _footprint(point: Vector3, frame: Basis, narrow: bool) -> bool:
	for axis: Vector3 in [frame.x,frame.z]:
		for signum: float in [-1.,1.]:
			var end := point+axis*.42*signum
			var hit := _hit(end)
			if not hit or hit.normal.y<.64 or absf(hit.position.y-end.y)>(.011 if narrow else .022):
				return false
		if narrow:
			break
	return true


func place(c: Dictionary, cache: Dictionary, domain: int, settings: Dictionary) -> Dictionary:
	var p: Vector2 = c.p
	var site: Dictionary = c.site
	var hit := _hit(Vector3(p.x,site.height,p.y))
	if not hit or hit.normal.y<.72:
		return {}
	var point: Vector3 = hit.position
	var normal: Vector3 = hit.normal
	var material := _material(point,cache)
	var fresh: Dictionary = terrain.freshwater.sample(p) if terrain.freshwater else {}
	var depth: float = (fresh.water_surface if fresh.get("body_id",0) else 0.)-point.y
	var decision := Distribution.choose(c,site,material,point.y,normal.y,depth)
	var kind := int(decision.x)
	if kind<0 or c.rank>=minf(decision.y,c.ceiling)*settings.Density*settings[C.GROUP[kind]]:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = Distribution.stream_seed(domain,c.slot,kind)
	var shape := rng.randi_range(0,C.VARIANTS-1)
	var length := rng.randf_range(C.CM[kind][0],C.CM[kind][1])*.01
	if length>.16 and not Distribution.clearance(c,domain,length):
		return {}
	var angle := rng.randf()*TAU
	if kind==C.DRIFT:
		angle = atan2(normal.z,normal.x)+PI*.5+rng.randf_range(-.47,.47)
	var frame := C.basis(normal,angle,length,rng)
	if length>.135 and not _footprint(point,frame,kind in [C.DRIFT,C.TWIG]):
		return {}
	var tint := C.tint(kind,shape,rng,site.get("regional_hardness",.5),depth>-.28 or site.get("wetland",0.)>.48)
	var sink := C.burial(kind,length,rng.randf())
	var reach := minf(settings.Distance,5.+length*59.)*rng.randf_range(.78,1.)
	return {"id":Vector3i(c.slot.x,kind,c.slot.y),"key":kind*C.VARIANTS+shape,
		"transform":Transform3D(frame,point-normal*sink),"color":tint,"reach":reach}
