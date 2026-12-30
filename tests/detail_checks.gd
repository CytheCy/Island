extends RefCounted
## Run within the isolated two-process 4B fixture. This harness never owns a save.
const C = preload("../art/details/catalog.gd")
const Forms = preload("../art/details/forms.gd")
const Distribution = preload("../art/details/distribution.gd")
const Batches = preload("../art/details/batches.gd")
var terrain: Node
var stream: Node
var tree: SceneTree


func _init(land: Node) -> void:
	terrain = land
	tree = land.get_tree()
	stream = land.details


func unit() -> void:
	for kind in C.NAMES.size():
		var costs := []
		for quality in 3:
			var triangles := 0
			for variant in C.VARIANTS:
				var mesh := Forms.new().build(kind,variant,quality)
				assert(mesh.get_surface_count()==1)
				var arrays := mesh.surface_get_arrays(0)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
				assert(arrays[Mesh.ARRAY_INDEX]==null)
				assert(vertices.size()>0 and vertices.size()%3==0 and normals.size()==vertices.size())
				for i in vertices.size():
					assert(vertices[i].is_finite() and vertices[i].length()<1.)
					assert(normals[i].is_finite() and absf(normals[i].length()-1.)<.001)
					if i%3==0:
						assert((vertices[i+1]-vertices[i]).cross(vertices[i+2]-vertices[i]).length()>1e-9)
				triangles += vertices.size()/3
			costs.append(triangles)
		print("TRIANGLES all three ",C.NAMES[kind]," ",costs)
	var slots := {}
	for key: Vector2i in [Vector2i(-1,-1),Vector2i(-1,0),Vector2i(0,-1),Vector2i.ZERO]:
		var a := Distribution.new()
		var b := Distribution.new()
		a.cell = key
		b.cell = key
		a.generate(stream.domain,1.)
		b.generate(stream.domain,1.)
		assert(a.candidates==b.candidates and a.candidates.size()>10)
		for candidate: Dictionary in a.candidates:
			assert(Distribution.address(candidate.p)==key and not slots.has(candidate.slot))
			slots[candidate.slot] = true
		assert(Distribution.stream_seed(stream.domain,key,C.CHIP)!=Distribution.stream_seed(stream.domain,key,C.GRAVEL))
	assert(Distribution.address(Vector2(-.01,-8.01))==Vector2i(-1,-2))
	var c := {"roll":.07,"mass":.8,"curve":0.,"patch":0.}
	var site := {"cliff":.1,"exposure":.1,"harbor":.8,"distance":8.}
	assert(Distribution.choose(c,site,5,1.22,1.,0.).x==C.SHELL)
	assert(Distribution.choose(c,site,5,2.,1.,0.).y<Distribution.choose(c,site,5,1.22,1.,0.).y)
	assert(Distribution.choose(c,site,5,1.,.59,0.).x<0)
	assert(Distribution.choose(c,site,5,1.,1.,.12).x<0)
	assert(Distribution.choose(c,site,5,1.,1.,.02).x==C.FLAT)
	assert(Distribution.choose(c,site,8,100.,.9,0.).x==C.ANGULAR)
	assert(C.burial(C.EMBEDDED,.4,.5)>C.burial(C.PEBBLE,.4,.5))
	print("DETAIL UNIT PASS ",slots.size())


func drain() -> void:
	for i in 2600:
		await tree.process_frame
		assert(stream.pending.size()<=2 and stream.cells.size()<=49)
		if stream.center!=Vector2i.MAX and stream.todo.is_empty() and stream.pending.is_empty() and not terrain.counts()[2]:
			return
	assert(false,"Streaming failed to drain")


func snapshot(origin: Vector3, radius := 6.) -> Dictionary:
	var found := {}
	var total := 0
	for key: Vector2i in stream.cells:
		for item: Dictionary in stream.cells[key]:
			total += 1
			var t: Transform3D = item.transform
			if origin.distance_to(t.origin)>radius:
				continue
			assert(not found.has(item.id))
			var bucket: Dictionary = stream.batches.buckets[item.key]
			assert(bucket.items[item.index].id==item.id)
			var hit: Dictionary = stream.support._hit(t.origin)
			assert(hit and hit.normal.y>=.71)
			var depth: float = hit.position.y-t.origin.y
			assert(depth>=-.004 and depth<.12)
			found[item.id] = [item.key,t.origin.snapped(Vector3.ONE*.001),item.color]
	assert(total==stream.batches.active and total<=stream.settings.Budget)
	return found


func exercise(lab: CanvasLayer) -> void:
	unit()
	for i in 5:
		lab._toggle_details(false)
		assert(not stream.enabled and not stream.batches.active and stream.batches.get_child_count()==0)
		lab._toggle_details(true)
		await tree.process_frame
	lab._gallery(9)
	assert(lab.bench.objects.active==3 and lab.gallery.selected==9)
	lab.navigate(1)
	assert(lab.gallery.selected==10)
	lab.walk()
	while terrain.get_parent().loading:
		await tree.physics_frame
	terrain.player.set_physics_process(false)
	var p := Vector3(584,1.52,-432)
	await visit(p)
	var base := snapshot(p)
	assert(base.size()>40)
	for q in [0,2,1]:
		stream.configure(q,true)
		await drain()
		var other := snapshot(p)
		var small := other if q==0 else base
		var large := base if q==0 else other
		assert(small.size()>0)
		for id: Vector3i in small:
			assert(large.has(id) and small[id]==large[id])
		if q==1:
			assert(base==other)
	stream.configure(1,true,{"Shell":0.})
	await drain()
	var fewer := snapshot(p)
	assert(fewer.size()<base.size())
	for id: Vector3i in fewer:
		assert(C.GROUP[id.y]!="Shell" and base[id]==fewer[id])
	stream.configure(1,true)
	await drain()
	for step: float in [8.,-.01,0.,-48.,0.,48.,0.]:
		await visit(p+Vector3.RIGHT*step)
		if not step:
			assert(snapshot(p)==base)
	assert(terrain.editor.apply("paint",p,1.5,2))
	await drain()
	assert(snapshot(p)!=base and stream.support._material(p,{})==2)
	assert(terrain.editor.history())
	await drain()
	assert(snapshot(p)==base)
	var invalidated: int = stream.invalidated
	assert(terrain.editor.apply("dig",p-Vector3.UP*.36,2.))
	assert(stream.invalidated>invalidated and stream.invalidated-invalidated<25)
	await drain()
	assert(stream.support._material(p-Vector3.UP*2.,{})==0)
	var hole := snapshot(p)
	assert(hole.size()<base.size())
	for entry: Array in hole.values():
		assert(Vector2(entry[1].x-p.x,entry[1].z-p.z).length()>1.3)
	assert(terrain.editor.history())
	await drain()
	assert(snapshot(p)==base)
	assert(terrain.editor.history(true))
	await drain()
	assert(snapshot(p)==hole)
	assert(terrain.editor.history())
	await drain()
	for point: Vector3 in [Vector3(96,1.52,1640),Vector3(-509,54.85,-797.5)]:
		await visit(point)
		var shore := snapshot(point)
		assert(not shore.is_empty())
		assert(terrain.editor.apply("dig",point-Vector3.UP*.25,1.75))
		await drain()
		assert(snapshot(point)!=shore)
		assert(terrain.editor.history())
		await drain()
		assert(snapshot(point)==shore)
	print("DETAIL STREAM PASS sand ",base.size()," excavated ",hole.size()," invalidations ",stream.invalidated)


func visit(p: Vector3) -> void:
	terrain.viewer.position = p
	for i in 12:
		await tree.physics_frame
	await drain()
