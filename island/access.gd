extends RefCounted
## Static, four-connected planning routes. Higher codes need more intervention.
const DIR := [-1,1,-512,512]
const SIZE := 512*512
var farm := PackedByteArray()
var settlement := PackedByteArray()
var difficulty := PackedByteArray()
var reach := PackedByteArray()
var parent := PackedInt32Array()
var terraces := PackedInt32Array()
var primary := 0
var wet := 0
var arable := 0
var routes := {}
var villages := 0


func build(p: RefCounted) -> void:
	for layer: PackedByteArray in [farm,settlement,difficulty,reach]:
		layer.resize(SIZE)
	parent.resize(SIZE)
	parent.fill(-1)
	var best := {}
	var targets := {}
	var remote := 0.
	for i: int in p.cells:
		wet += int(p.wetland[i]>=128 and p.basin[i]<0)
		if p.land[i]!=1 or p.distance[i]<12 or p.basin[i]>=0:
			continue
		var slope: float = p.gradient(i).length()
		var rough := absf(p.curvature(i))*8.
		var factor := maxf(slope,rough*.57)+.13*smoothstep(.56,.93,p.grade[i])
		if factor>.88:
			continue
		difficulty[i] = 1 if factor<.21 else (2 if factor<.43 else 3)
		if p.channel[i] or p.wetland[i]>=128:
			difficulty[i] = 4
			continue
		if p.stream_distance[i]<16 or p.fresh_distance[i]<16 or p.heights[i]<2. or p.grade[i]>.69:
			continue
		var ease: float = (1.-smoothstep(.10,.30,factor))*(1.-p.wetland[i]/255.)
		settlement[i] = roundi(255*ease*(1.-smoothstep(40.,90.,p.heights[i])))
		var water := 1.-absf(p.moisture[i]/255.-.5)*.74
		farm[i] = roundi(settlement[i]*water*smoothstep(.7,3.,p.soil[i])*smoothstep(24.,88.,p.distance[i]))
		arable += int(farm[i]>=160)
		if settlement[i]>190:
			var range_m: float = p.point(i).distance_squared_to(p.harbors[0].shore)
			if range_m>remote:
				remote = range_m
				targets.Remote = i
			var scores := [farm[i]*(1.+p.valley[i]/255.),farm[i]*(1.-p.moisture[i]/255.)*p.soil[i],settlement[i]*minf(140.,p.distance[i])]
			for j in 3:
				if scores[j]>best.get(j,0.):
					best[j] = scores[j]
					targets[["Farm","Orchard","Village"][j]] = i
	if p.cancelled:
		return
	primary = p.usable_harbors.find(1)
	var high := 0.
	for j in p.harbors.size():
		var harbor: Dictionary = p.harbors[j]
		var i: int = p.index(harbor.shore)
		var area := _terrace(p,i) if p.usable_harbors[j] else 0
		terraces.append(area)
		villages += int(area>=6400)
		var score := float(harbor.score)+minf(area/10000.,1.)
		if p.usable_harbors[j] and score>high:
			high = score
			primary = j
		targets["Harbor %d"%j] = i
	var start: int = targets["Harbor %d"%primary]
	_connect(p,start)
	targets.Summit = p.index(Vector2(p.info.summit.x,p.info.summit.z))
	if p.route:
		targets.Approach = p.index(Vector2(p.route[0].x,p.route[0].z))
	for label: String in ["Ridge","Valley","Meadow","Bluff"]:
		if p.views.has(label):
			var site: Vector3 = p.views[label]
			targets[label] = p.index(Vector2(site.x,site.z))
	for name: String in targets:
		routes[name] = _path(p,targets[name])


func _terrace(p: RefCounted, start: int) -> int:
	var queue := PackedInt32Array([start])
	var visited := {start:true}
	var area := 0
	var nearby := 0
	var head := 0
	var origin: Vector2 = p.point(start)
	while head<queue.size():
		var i := queue[head]
		head += 1
		if settlement[i]>=180 and p.soil[i]>1.2 and p.distance[i]>=32:
			area += 64
			nearby += int(origin.distance_squared_to(p.point(i))<=96*96)
		for d: int in DIR:
			var k := i+d
			if visited.has(k) or difficulty[k]!=1 or p.stream_distance[k]<16 or p.fresh_distance[k]<16:
				continue
			if absf(p.heights[i]-p.heights[k])>1.52 or origin.distance_squared_to(p.point(k))>224*224:
				continue
			visited[k] = true
			queue.append(k)
	return area if nearby>=24 else 0


func _connect(p: RefCounted, start: int) -> void:
	# Expand cheaper classes first. Preserve every earlier parent chain.
	var queue := PackedInt32Array([start])
	parent[start] = start
	for tier in range(1,5):
		var head := 0
		var step: float = [0.,1.52,3.44,6.4,6.4][tier]
		while head<queue.size():
			var i := queue[head]
			head += 1
			if not reach[i]:
				reach[i] = tier
			for d: int in DIR:
				var k := i+d
				if parent[k]<0 and difficulty[k] and difficulty[k]<=tier and absf(p.heights[i]-p.heights[k])<=step:
					parent[k] = i
					queue.append(k)


func _path(p: RefCounted, goal: int) -> Dictionary:
	var path := PackedInt32Array()
	var change := 0.
	var crossings := 0
	var i := goal
	while parent[i]>=0:
		path.append(i)
		crossings += int(difficulty[i]==4)
		if parent[i]==i:
			break
		change += absf(p.heights[i]-p.heights[parent[i]])
		i = parent[i]
	path.reverse()
	return {"cells":path,"class":reach[goal],"length":maxi(0,path.size()-1)*8,
		"vertical":change,"crossings":crossings}


# Optional, higher-clearance ascent. Search down from several crest samples.
# Keep the original summit path available even if this stricter test fails.
func walk_in(p: RefCounted) -> PackedVector3Array:
	var top: Vector3 = p.info.summit
	var peak: int = p.index(Vector2(top.x,top.z))
	var toward := PackedInt32Array()
	toward.resize(SIZE)
	for band in [0,3,6]:
		toward.fill(-1)
		var queue := PackedInt32Array()
		for z in range(-band,band+1):
			for x in range(-band,band+1):
				var k := peak+512*z+x
				if x*x+z*z<=band*band and p.heights[k]>top.y-18. and _gentle(p,k):
					queue.append(k)
					toward[k] = k
		var head := 0
		while head<queue.size():
			var i := queue[head]
			head += 1
			if p.heights[i]<32 and difficulty[i] in [1,2] and p.distance[i]>32:
				var path := PackedVector3Array()
				while toward[i]!=i:
					path.append(p.site_at(i))
					i = toward[i]
				path.append(p.site_at(i))
				return path
			for d: int in DIR:
				var k := i+d
				if toward[k]<0 and absf(p.heights[k]-p.heights[i])<4.35 and _gentle(p,k):
					toward[k] = i
					queue.append(k)
	return PackedVector3Array()


func _gentle(p: RefCounted, i: int) -> bool:
	return p.distance[i]>16 and p.grade[i]<.69 and p.basin[i]<0 and not p.channel[i] and p.gradient(i).length()<.55 and absf(p.curvature(i))<.046
