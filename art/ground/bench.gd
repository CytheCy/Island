extends MeshInstance3D
## Non-colliding Art Lab cross section. Use the same CUSTOM1 byte layout as
## the mesher. Holding at altitude keeps it clear of edited terrain and sea.
const Surfaces = preload("surfaces.gd")
const SECTION := [Vector2(3,0),Vector2(0,0),Vector2(-1.65,.62),Vector2(-1.65,1.37),Vector2(-4,1.37)]
var mode := 0
var display := ShaderMaterial.new()


func build(index: int, camera: Camera3D, art: RefCounted) -> void:
	mode = index
	var ids: Array = Surfaces.IDS[mode]
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var packed := PackedInt32Array()
	var indices := PackedInt32Array()
	for j in SECTION.size()-1:
		var a: Vector2 = SECTION[j]
		var b: Vector2 = SECTION[j+1]
		var normal := Vector3(0,a.x-b.x,b.y-a.y).normalized()
		for i in range(-16,17):
			var x := i*.25
			for point: Vector2 in [a,b]:
				var offset := vertices.size()
				vertices.append(Vector3(x,point.y,point.x))
				normals.append(normal)
				var slot := clampf(x/2.+1.5,0.,3.)
				var first := floori(slot)
				var other := mini(3,first+1)
				var blend := roundi(smoothstep(.35,.65,slot-first)*255)
				packed.append(ids[first]|(ids[other]<<8))
				packed.append((255-blend)|(blend<<8))
				if i<16 and point==a:
					indices.append_array([offset,offset+1,offset+2,offset+2,offset+1,offset+3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	var zeros := PackedFloat32Array()
	zeros.resize(vertices.size()*4)
	arrays[Mesh.ARRAY_CUSTOM0] = zeros
	arrays[Mesh.ARRAY_CUSTOM1] = packed.to_byte_array().to_float32_array()
	arrays[Mesh.ARRAY_INDEX] = indices
	var model := ArrayMesh.new()
	model.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},(Mesh.ARRAY_CUSTOM_RG_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)|(Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT))
	mesh = model
	position = Vector3(0,600,0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.near = .05
	camera.far = 12.
	camera.position = position+Vector3(0,2.85,3.25)
	camera.look_at(position+Vector3(0,.41,-.36))
	update_material(art)


func update_material(art: RefCounted) -> void:
	if art.detailed():
		if not display.shader:
			display = art.ground.duplicate()
		display.set_shader_parameter("study",mode)
		material_override = display
	else:
		material_override = art.ground if art.style else art.baseline


const Catalog = preload("../details/catalog.gd")
const Batches = preload("../details/batches.gd")
var objects: Batches


func populate(quality: int, family := -1) -> void:
	if objects:
		objects.free()
	objects = Batches.new()
	add_child(objects)
	objects.geometry = quality
	var rng := RandomNumberGenerator.new()
	rng.seed = 1482+mode
	if family>=0:
		for j in Catalog.VARIANTS:
			_example(family,j,Vector3((j-1)*.58,0,.83),.46,rng)
		return
	var groups: Array = [[],[4,6,12,17],[6,6,3,18],[7,8,9,0,11],[0,1,2,5],[0,1,5,12,6],[17,15,14,13,16,12,18]][mode]
	for i in 4:
		for j in (27 if mode==6 else (6 if mode==1 else 16)):
			var kind: int = groups[i] if j%3 else groups[rng.randi_range(0,groups.size()-1)]
			var size := rng.randf_range(Catalog.CM[kind][0],Catalog.CM[kind][1])*.01
			var p := Vector3(-3.+2.*i+rng.randf_range(-.8,.8),0,rng.randf_range(.27,1.68))
			_example(kind,j%3,p,size,rng)


func _example(kind: int, shape: int, p: Vector3, size: float, rng: RandomNumberGenerator) -> void:
	var frame := Catalog.basis(Vector3.UP,rng.randf_range(-.48,.48),size,rng)
	p.y -= Catalog.burial(kind,size,.3)
	objects.insert({"key":kind*Catalog.VARIANTS+shape,"transform":Transform3D(frame,p),
		"color":Catalog.tint(kind,shape,rng),"reach":16.})
