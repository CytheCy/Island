extends RefCounted
## Advisory terrain probes. Neither a replacement for move_and_slide nor an
## authorization to cross the boundary of a collider's verified lifetime.
enum State { SUPPORTED, OBSTACLE, GAP, WATER, DATA, PUBLICATION, UNKNOWN }
const LABELS := ["supported","obstacle","gap","water","pending data","pending collision","uncertain"]
var reaction := .35
var braking := 6.
var terrain: Node
var space: PhysicsDirectSpaceState3D
var cast := PhysicsShapeQueryParameters3D.new()
var wheel := SphereShape3D.new()
var capsule := CapsuleShape3D.new()
var ray := PhysicsRayQueryParameters3D.new()


func _init(land: Node) -> void:
	terrain = land
	space = land.get_world_3d().direct_space_state
	wheel.radius = .16
	capsule.radius = .35
	capsule.height = 1.8
	cast.exclude = [land.player.get_rid()]
	ray.exclude = cast.exclude
	ray.collision_mask = 1


func deceleration(grade := 0.) -> float:
	# Positive grade is uphill. Ignore uphill assistance.
	return braking+9.81*minf(0.,sin(atan(grade)))


func stopping(speed: float, grade := 0.) -> float:
	var a := deceleration(grade)
	return reaction*speed+speed*speed/(2.*a) if a>0. else INF


func speed_limit(distance: float, grade := 0.) -> float:
	var a := deceleration(grade)
	if a<=0. or distance<=0.:
		return 0.
	var lag := reaction*a
	return sqrt(lag*lag+2.*a*distance)-lag


# Account for time until the next probe. Never grant acceleration
# beyond a verified prefix even when the last station was supported.
func advice(result: Dictionary, speed: float, interval: float) -> Dictionary:
	var available := maxf(0.,result.meters-speed*maxf(0.,interval))
	var limit := speed_limit(available,result.grade)
	var action := "brake" if speed>limit else ("hold" if speed>=limit-.5 else "below limit")
	return {"action":action,"limit":limit}


func _solid(p: Vector3) -> bool:
	return terrain.brush.get_voxel_f(Vector3i((p*2.).round()))<0.


# Reference is an expected foot position, never a substitute for contact.
# A miss alone cannot distinguish unpublished triangles from an excavation.
func station(reference: Vector3, pedestrian: bool, span := 1.) -> Dictionary:
	if not is_finite(span) or span<=0. or span>12.:
		return {"state":State.UNKNOWN}
	if not reference.is_finite() or not terrain.config.bounds.grow(-span-1.).has_point(reference):
		return {"state":State.UNKNOWN}
	var half := Vector3(2,ceili(span*2.)+2,2)
	if not terrain.brush.is_area_editable(AABB((reference*2.).floor()-half,half*2.+Vector3.ONE)):
		return {"state":State.DATA}
	if not terrain.can_move(reference):
		return {"state":State.PUBLICATION}
	ray.from = reference+Vector3.UP*span
	ray.to = reference-Vector3.UP*span
	var hit: Dictionary = terrain.vertical_hit(ray)
	if not hit:
		# A raised bank may put the entire short ray inside matter.
		if _solid(ray.from):
			ray.to = ray.from
			ray.from += Vector3.UP*3.
			if terrain.vertical_hit(ray):
				return {"state":State.OBSTACLE}
			return {"state":State.UNKNOWN}
		# Require evidence at the old support depth as well as a lower floor.
		if _solid(ray.to):
			return {"state":State.PUBLICATION}
		ray.from = ray.to
		ray.to -= Vector3.UP*3.
		if terrain.vertical_hit(ray):
			return {"state":State.GAP}
		return {"state":State.UNKNOWN}
	var p: Vector3 = hit.position
	if not terrain.can_move(p):
		return {"state":State.PUBLICATION}
	if hit.normal.y<(.66 if pedestrian else .82):
		return {"state":State.OBSTACLE}
	if not _solid(p-Vector3.UP*.5) or _solid(p+Vector3.UP*.5):
		return {"state":State.PUBLICATION}
	if terrain.freshwater:
		var water: Dictionary = terrain.freshwater.sample(Vector2(p.x,p.z))
		if water.body_id and water.water_surface>p.y:
			return {"state":State.WATER}
	if p.y<0. and terrain.config.plan and not terrain.config.plan.land[terrain.config.plan.index(Vector2(p.x,p.z))]:
		return {"state":State.WATER}
	cast.shape = capsule if pedestrian else wheel
	cast.collision_mask = 1
	cast.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*(1.5 if pedestrian else .76))
	cast.motion = Vector3.DOWN*1.2
	var fractions := space.cast_motion(cast)
	if fractions.size()!=2 or fractions[0]>=1.:
		return {"state":State.UNKNOWN}
	return {"state":State.SUPPORTED,"point":p}


# Overlapping downward footprints plus a continuous clearance sweep between
# contacts. A horizontal sweep alone would coast right over an open hole.
func _blocked(a: Vector3, b: Vector3, pedestrian: bool) -> bool:
	cast.shape = capsule if pedestrian else wheel
	cast.collision_mask = 5
	cast.transform = Transform3D(Basis.IDENTITY,a+Vector3.UP*(1.22 if pedestrian else .44))
	cast.motion = Vector3.ZERO
	if space.intersect_shape(cast,1):
		return true
	if a==b:
		return false
	cast.motion = b-a
	var fractions := space.cast_motion(cast)
	return fractions.size()!=2 or fractions[0]<1.


func corridor(origin: Vector3, heading: Vector3, length: float, pedestrian: bool) -> Dictionary:
	var direction := heading.slide(Vector3.UP).normalized()
	var right := direction.cross(Vector3.UP)
	var feet := [Vector3.ZERO] if pedestrian else [
		direction*1.3+right*.8,direction*1.3-right*.8,
		-direction*1.3+right*.8,-direction*1.3-right*.8]
	var result := {"meters":0.,"limit":0.,"state":State.UNKNOWN,"grade":0.}
	if direction.is_zero_approx() or not direction.is_finite() or not is_finite(length) or length<0.:
		return result
	var previous := PackedVector3Array()
	previous.resize(feet.size())
	var horizon := minf(length,96.)
	for i in range(ceili(horizon*4.)+1):
		var d := minf(horizon,i*.25)
		for j in feet.size():
			var p: Vector3 = origin+direction*d+feet[j]
			if i:
				p.y = previous[j].y
			var check := station(p,pedestrian,1. if i==0 else .55)
			if check.state!=State.SUPPORTED:
				result.state = check.state
				return result
			var q: Vector3 = check.point
			var old := previous[j] if i else q
			if absf(q.y-old.y)>.32 or _blocked(old,q,pedestrian):
				result.state = State.OBSTACLE
				return result
			if i:
				result.grade = minf(result.grade,(q.y-old.y)/maxf(.001,d-result.meters))
			previous[j] = q
		result.meters = d
		result.limit = speed_limit(d,result.grade)
	result.state = State.SUPPORTED if length<=horizon else State.UNKNOWN
	return result
