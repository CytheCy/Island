extends Node3D
const Library = preload("library.gd")
const Forms = preload("forms.gd")
var library: Library


func display(camera: Camera3D, art: RefCounted, family: int, settings: Dictionary) -> void:
	if not library:
		library = Library.new(art)
	for child in get_children():
		child.free()
	position = Vector3(0,600,0)
	var shelf := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(42,36)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("948e7d")
	mat.roughness = .94
	plane.material = mat
	shelf.mesh = plane
	add_child(shelf)
	for j in Forms.VARIANTS:
		var stone := MeshInstance3D.new()
		var key := family*Forms.VARIANTS+j
		stone.mesh = library.mesh(key,settings.Geometry)
		stone.position = Vector3((j%5-2)*1.31,-stone.mesh.get_aabb().position.y*.69,floori(j/5.)*1.63-.815)
		stone.material_override = library.appearance(key,Vector3(.54,.64,0.),100.,settings.Palette)
		stone.cast_shadow = 1 if settings.Shadows else 0
		add_child(stone)
	camera.far = 14.
	camera.near = .035
	var index: int = settings.Variant
	if index<0:
		camera.position = position+Vector3(0,2.95,3.64)
		camera.look_at(position+Vector3.UP*.31)
	else:
		var target := get_child(index+1).global_position as Vector3
		camera.position = target+Vector3(.23,.41,1.04)
		camera.look_at(target+Vector3.UP*.1)
