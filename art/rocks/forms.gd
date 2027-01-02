extends RefCounted
## Length is one local X unit. The shoulder crosses Y=0. A split or
## stratified mass owns separate hulls so the break stays open in physics.
const NAMES := ["Glacial oval","Flat slab","Joint block","Keel","Split stone","Beds","Surf worn","Embedded","Quartz breccia","Erratic","Talus"]
const VARIANTS := 10
# height, breadth, superellipse exponent, surface irregularity
const PROFILES := [
	[.68,.87,.93,.055],[.37,.84,.77,.05],[.77,.79,.54,.093],
	[.54,.51,.79,.083],[.69,.8,.62,.064],[.55,.79,.63,.062],
	[.51,.81,.97,.068],[.7,.82,.68,.078],[.72,.82,.69,.1],
	[.86,.85,.75,.092],[.64,.69,.57,.12]]
const PALETTE := ["888d90","758394","5c6575","505559","a39889","81756a","727e71","aba99e"]
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var hulls: Array[PackedVector3Array] = []
var exponent: float
var phase: float
var tilt: Vector2
var bump: float
var skew: float
var sides: int
var level: int
var smooth_weight: float
var cursor := 0


func build(key: int, quality: int) -> ArrayMesh:
	var family := floori(float(key)/VARIANTS)
	var profile: Array = PROFILES[family]
	var rng := RandomNumberGenerator.new()
	rng.seed = 36701+key*139
	level = quality
	exponent = profile[2]*rng.randf_range(.84,1.08)
	phase = rng.randf_range(-PI,PI)
	tilt = Vector2(rng.randf_range(-.22,.22),rng.randf_range(-.15,.15))
	bump = profile[3]
	skew = rng.randf_range(-.22,.22)
	sides = [6,10,16][level]
	smooth_weight = .54*smoothstep(.55,.96,exponent)
	var pieces := 3 if family==10 else (2 if family==4 or family==5 else 1)
	var count: int = pieces*6*sides*[3,4,6][level]
	vertices.resize(count)
	colors.resize(count)
	normals.resize(count)
	cursor = 0
	var size := Vector3(1.,profile[0]*rng.randf_range(.76,1.08),profile[1]*rng.randf_range(.81,1.09))
	match family:
		4:
			var split := rng.randf_range(.4,.63)
			_piece(Vector3((split-1.)*.48,0,0),size*Vector3(split,1.,1.))
			_piece(Vector3(split*.48,-.04,.035),size*Vector3(1.-split,.88,.88))
		5:
			_piece(Vector3(0,-size.y*.17,0),size*Vector3(1,.66,1))
			_piece(Vector3(.04,size.y*.18,.01),size*Vector3(.87,.56,.94))
		10:
			_piece(Vector3(-.105,0,0),size*Vector3(.76,1,.92))
			_piece(Vector3(.28,-.04,-.11),size*Vector3(.41,.62,.62))
			_piece(Vector3(.24,-.05,.21),size*Vector3(.35,.46,.52))
		_:
			_piece(Vector3.ZERO,size)
	assert(cursor==count)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result


func _power(x: float) -> float:
	return signf(x)*pow(absf(x),exponent)


func _piece(center: Vector3, size: Vector3) -> void:
	var points := PackedVector3Array()
	var bands: Array = [[-.72,.14,.76],[-.82,-.32,.24,.76],[-.86,-.53,-.12,.32,.66,.88]][level]
	for t: float in bands:
		var radius := pow(1.-pow(absf(t),2./exponent),exponent*.5)
		for j in sides:
			var a := TAU*j/sides+.15*phase+.07*t
			var r := radius*(1.+bump*(sin(3.*a+phase+t)+.58*cos(5.*a-phase-2.*t)))
			var x := _power(cos(a))*r
			var z := _power(sin(a))*r*(1.+skew*x)
			var y := t+tilt.dot(Vector2(x,z))+.48*bump*sin(a*4.+phase*t)
			points.append(center+size*.5*Vector3(x+skew*t,y,z+.09*t))
	var bottom := center-size*.5*Vector3(skew,1.,.09)
	var top := center+size*.5*Vector3(skew,1.,.09)
	var last := points.size()-sides
	for j in sides:
		var k := (j+1)%sides
		_face(bottom,points[k],points[j],center)
		_face(top,points[last+j],points[last+k],center)
		for i in bands.size()-1:
			var a := i*sides+j
			var b := i*sides+k
			_face(points[a],points[b],points[a+sides],center)
			_face(points[b],points[b+sides],points[a+sides],center)
	points.append(top)
	points.append(bottom)
	hulls.append(points)
	phase += 1.61
	tilt *= .72


func _face(a: Vector3,b: Vector3,c: Vector3,center: Vector3) -> void:
	var n := (c-a).cross(b-a).normalized()
	if n.dot(a-center)<0.:
		var swap := b
		b = c
		c = swap
		n = -n
	for p: Vector3 in [a,b,c]:
		vertices[cursor] = p
		normals[cursor] = n.lerp((p-center).normalized(),smooth_weight).normalized()
		var value := .72+.31*smoothstep(-.16,.19,p.y)
		colors[cursor] = Color(value,value,value)
		cursor += 1
