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
