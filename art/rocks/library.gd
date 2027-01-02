extends RefCounted
const Forms = preload("forms.gd")
var meshes := {}
var shapes := {}
var sources := {}
var mesh_us := 0
var hull_us := 0
var peak_mesh_us := 0
var surface := ShaderMaterial.new()


func _init(art: RefCounted) -> void:
	surface.shader = preload("stone.gdshader")
	surface.set_shader_parameter("wash",art.surfaces.material.get_shader_parameter("wash"))
	surface.set_shader_parameter("swatches",art.live)


func mesh(key: int, level: int) -> ArrayMesh:
	var index := key*3+level
	if not meshes.has(index):
		var start := Time.get_ticks_usec()
		var form := Forms.new()
		meshes[index] = form.build(key,level)
		var elapsed := Time.get_ticks_usec()-start
		mesh_us += elapsed
		peak_mesh_us = maxi(peak_mesh_us,elapsed)
		if level==1:
			sources[key] = form.hulls
	return meshes[index]


func collision(key: int) -> Array:
	if not shapes.has(key):
		mesh(key,1)
		var start := Time.get_ticks_usec()
		var parts := []
		for points: PackedVector3Array in sources[key]:
			var hull := ConvexPolygonShape3D.new()
			hull.points = points
			hull.margin = .004
			parts.append(hull)
		shapes[key] = parts
		sources.erase(key)
		hull_us += Time.get_ticks_usec()-start
	return shapes[key]


func appearance(key: int, climate: Vector3, reach: float, palette := -1) -> ShaderMaterial:
	var mat: ShaderMaterial = surface.duplicate()
	var index := palette
	if index<0:
		index = [4,5,6,0,7,1,2,3][clampi(int(climate.x*6.)+key%5-1,0,7)]
	var color := Color(Forms.PALETTE[index])
	mat.set_shader_parameter("pigment",Vector3(color.r,color.g,color.b))
	mat.set_shader_parameter("climate",climate)
	mat.set_shader_parameter("reach",reach)
	return mat
