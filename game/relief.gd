extends SubViewport
## On-demand 16 m chart surface. The editable voxel scene stays unopened.
var camera := Camera3D.new()
var azimuth := 0.
var tilt := .87
var width := 4450.


func setup(plan: RefCounted) -> void:
	size = Vector2i(768,768)
	own_world_3d = true
	transparent_bg = true
	var model := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_texture = ImageTexture.create_from_image(plan.chart)
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	for z in 256:
		for x in 256:
			var k := 2*x+1024*z
			var p: Vector2 = plan.point(k)
			var level := maxf(0.,plan.heights[k])
			if plan.basin[k]>=0:
				var s: Dictionary = plan.water.sample(p)
				if s.body_id:
					level = s.water_surface
			vertices.append(Vector3(p.x,level,p.y))
			uv.append((Vector2(x,z)*2.+Vector2.ONE*.5)/512.)
			if x<255 and z<255:
				var i := 256*z+x
				for off: int in [0,1,256,256,1,257]:
					indices.append(i+off)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	model.mesh = mesh
	model.material_override = material
	add_child(model)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 11000.
	add_child(camera)
	refresh()


func refresh() -> void:
	camera.size = width
	camera.position = Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,azimuth)*6000.
	camera.look_at(Vector3.ZERO)
	render_target_update_mode = SubViewport.UPDATE_ONCE


func navigate(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.double_click:
			width = 4450.
			tilt = .87
			azimuth = 0.
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			width = clampf(width*(.85 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./.85),900.,5800.)
	elif event is InputEventMouseMotion and event.button_mask:
		azimuth -= event.relative.x*.009
		tilt = clampf(tilt+event.relative.y*.006,.12,1.55)
	else:
		return
	refresh()
