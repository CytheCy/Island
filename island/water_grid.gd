extends RefCounted
## Sparse 2 m bed vertices. Quad keys address the NW corner in the 2048² image.
const Field = preload("field.gd")
const ROW := 2048
const CORNERS := [0,1,2048,2049]
var bed: Dictionary[int,float] = {}
var surface: Dictionary[int,float] = {}
var banks: Dictionary[int,float] = {}
var owner: Dictionary[int,int] = {}
var types := {}
var sights := {}
var quads: Dictionary[int,PackedFloat32Array] = {}
var ids: Dictionary[int,int] = {}
var area := 0.
var cascades := 0
var deposit := PackedFloat32Array()
var levels := {}
var base := PackedFloat32Array()


static func key(p: Vector2) -> int:
	return (floori(p.y*.5)+1024)*ROW+floori(p.x*.5)+1024


static func position(k: int) -> Vector2:
	return Vector2(k%ROW-1024,(k>>11)-1024)*2.


func _height(k: int) -> float:
	var i := (k>>12)*1024+((k%ROW)>>1)
	var h := base[i]
	if k&1:
		h = (h+base[i+1])*.5
	if k&ROW:
		h = (h+(base[i+1024]+base[i+1024+(k&1)])*.5)*.5
	return h


func build(plan: RefCounted) -> void:
	base = Field.refine(plan.heights,plan.distance)
	deposit.resize(1024*1024)
	for pond: Dictionary in plan.ponds:
		types[-pond.id] = pond.type
		if plan.shape_controls:
			for i: int in pond.cells:
				if plan.receiver[i]==i:
					levels[i] = pond.level
		for i: int in pond.cells:
			var center := key(plan.point(i))
			for z in range(-4,5):
				for x in range(-4,5):
					var k := center+x+ROW*z
					if _height(k)<pond.level and (plan.watershed[plan.index(position(k))]==pond.id or (plan.shape_controls and pond.type=="lake" and levels.get(plan.watershed[plan.index(position(k))])==pond.level)):
						surface[k] = pond.level
						owner[k] = -pond.id
						deposit[(k>>12)*1024+((k%ROW)>>1)] = -1.
		if not sights.has("Pond"):
			sights.Pond = _site(plan.point(pond.id),pond.level)
	for j in plan.streams.size():
		_stream(plan,j)
	for j in plan.streams.size():
		if plan.streams[j].wet:
			_center(plan,j)
	for k in surface:
		for offset: int in CORNERS:
			var q := k-offset
			if not quads.has(q):
				_quad(q,owner[k])
	# Reuse the immutable 4 m grid once at launch. Compaction drops the whole grid.
	banks.clear()


func _site(p: Vector2, h: float) -> Vector3:
	return Vector3(p.x,h,p.y)


func _level(plan: RefCounted, i: int) -> float:
	if not plan.land[i]:
		return 0.
	var h: float = plan.heights[i]
	if levels.has(plan.watershed[i]):
		h = maxf(h,levels[plan.watershed[i]])
	elif plan.basin[plan.watershed[i]]>=0:
		h = maxf(h,surface[key(plan.point(plan.watershed[i]))])
	return h


func _stream(plan: RefCounted, j: int) -> void:
	var stream: Dictionary = plan.streams[j]
	types[j+1] = "stream" if stream.wet else "seasonal"
	var best := {}
	var path: PackedInt32Array = stream.cells
	var peak := 0.
	for n in path.size():
		var i := path[n]
		var dest: int = plan.receiver[i]
		if dest==i:
			continue
		var a: Vector2 = plan.point(i)
		var b: Vector2 = plan.point(dest)
		var start := _level(plan,i)
		var finish := _level(plan,dest)
		var drop := start-finish
		assert(drop>=0)
		var slope := drop/a.distance_to(b)
		var volume := smoothstep(2.,7.5,log(float(plan.catchment[i])))
		var width := (2.1+volume*1.65-.55*minf(1.,slope))*(1. if stream.wet else .81)
		if plan.shape_controls:
			width *= lerpf(.52,1.,smoothstep(0.,5.,n))*(.92+.21*plan.settings[17])
		var depth := (.44+.32*volume+minf(.19,peak*.042))*(1. if stream.wet else .58)
		peak = drop
		var label := "Creek" if stream.wet else "Seasonal"
		if n==path.size()>>1 and not sights.has(label):
			sights[label] = _site(a,start)
		if stream.wet:
			if n==0 and stream.spring:
				sights.Spring = _site(a,start)
			if slope>.42 and plan.grade[i]>.38:
				cascades += 1
				sights.Cascade = _site(a,start)
			if not plan.land[dest]:
				sights.Outlet = _site(a,start)
		# Shorten corners without changing the order or grade of the routed nodes.
		var origin := key(a)
		if n>0:
			a += (plan.point(path[n-1])+b-2*a)*.19
		if n+2<path.size() or (n+1<path.size() and stream.end!=dest):
			b += (plan.point(i)+plan.point(plan.receiver[dest])-2*b)*.19
		var delta := b-a
		for z in range(-5,6):
			for x in range(-5,6):
				var k := origin+x+ROW*z
				if owner.get(k,0)<0:
					continue
				var rel := position(k)-a
				var t := clampf(rel.dot(delta)/delta.length_squared(),0.,1.)
				var bend := sin(t*PI)*1.08*sin(i*.21)*(1.-minf(1.,slope*2.))
				var d := (rel-delta*t-delta.orthogonal().normalized()*bend).length()
				if d>=width+1.8 or d>=best.get(k,INF):
					continue
				var ground := _height(k)
				if ground<=0:
					continue
				best[k] = d
				var level := lerpf(start,finish,t)
				if not plan.land[dest]:
					level = minf(level,ground+.12)
				var profile := depth*(1.-smoothstep(0.,width,d))
				var y := lerpf(ground,level-profile+.17*smoothstep(.6*width,width,d),1.-smoothstep(width*.76,width+1.8,d))
				bed[k] = maxf(.04,clampf(y,ground-2.4,ground+1.1))
				if d<width+(.65 if plan.shape_controls and not stream.wet else 0.) and (k&2049)==0:
					deposit[(k>>12)*1024+((k%ROW)>>1)] = .78+.22*minf(1.,slope*3.)
				if stream.wet:
					banks[k] = level
				if stream.wet and d<=width and level>bed[k]:
					surface[k] = level
					owner[k] = j+1


func _quad(q: int, id: int) -> void:
	var data := PackedFloat32Array()
	var mean := 0.
	var count := 0
	for offset: int in CORNERS:
		if owner.has(q+offset):
			mean += surface[q+offset]
			count += 1
	mean /= count
	for offset: int in CORNERS:
		var k := q+offset
		var ground := bed[k] if bed.has(k) else _height(k)
		var y := surface[k] if owner.has(k) else (mean if id<0 else minf(ground-.12,banks.get(k,ground)))
		data.append(y)
		data.append(y-ground if owner.has(k) else minf(-.08,y-ground))
	quads[q] = data
	ids[q] = owner.get(q,id)
	area += count


# Use the same diagonal and linear interpolation as the mesh.
func sample(p: Vector2, hidden: Dictionary = {}) -> Dictionary:
	var k := key(p)
	var result := {"body_id":0,"body_type":"dry","water_surface":NAN,"water_depth":0.,"streambed":bed.has(k)}
	if not quads.has(k) or hidden.has(k):
		return result
	var a := quads[k]
	var f := (p-position(k))*.5
	var j := 0
	if f.x+f.y>1.:
		j = 6
		f = Vector2.ONE-f
	var w := Vector3(1.-f.x-f.y,f.x,f.y)
	var depth := w.dot(Vector3(a[j+1],a[(j^2)+1],a[(j^4)+1]))
	if depth>0.:
		result.body_id = ids[k]
		result.body_type = types[ids[k]]
		result.water_surface = w.dot(Vector3(a[j],a[j^2],a[j^4]))
		result.water_depth = depth
	return result


func terrain(plan: RefCounted) -> PackedFloat32Array:
	var coarse := base if not base.is_empty() else Field.refine(plan.heights,plan.distance)
	base = PackedFloat32Array()
	var grid := PackedFloat32Array()
	grid.resize(ROW*ROW)
	# This 1024-square lattice wraps at the end of the flat array (even
	# on the last column). Preserve the intermediate float32 rounding.
	const WRAP := 1024*1024-1
	assert(coarse.size()==WRAP+1)
	for i in coarse.size():
		var j := (i>>10)*4096+(i&1023)*2
		var b := (i+1)&WRAP
		var c := (i+1024)&WRAP
		grid[j] = coarse[i]
		grid[j+1] = (coarse[i]+coarse[b])*.5
		grid[j+ROW] = (coarse[i]+coarse[c])*.5
		grid[j+ROW+1] = (grid[j+1]+(coarse[c]+coarse[(c+1)&WRAP])*.5)*.5
	for k in bed:
		grid[k] = bed[k]
	return grid


# Pin the thalweg on the 2 m lattice. Smoothed banks can move laterally,
# but a corner must never skip the wetted center or reverse its grade.
func _center(plan: RefCounted, j: int) -> void:
	for i: int in plan.streams[j].cells:
		var dest: int = plan.receiver[i]
		var a := _level(plan,i)
		var b := _level(plan,dest)
		for step in (4 if plan.land[dest] else 1):
			var t := step*.25
			var k := key(plan.point(i).lerp(plan.point(dest),t))
			if owner.get(k,0)<0:
				continue
			var y := lerpf(a,b,t)
			var ground := _height(k)
			if ground<=0.:
				continue
			var depth := clampf(y-bed.get(k,ground),.27,.96)
			bed[k] = maxf(.025,y-depth)
			owner[k] = j+1
			surface[k] = y
