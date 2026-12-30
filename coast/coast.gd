extends Node3D
## Fixed miniature cove for render and traversal tests. No world data lives here.

const Facets = preload("facets.gd")
const SPAWN := Vector2(0, 15)
var rng := RandomNumberGenerator.new()
var sun := DirectionalLight3D.new()
var waves := ShaderMaterial.new()
var flowers := MeshInstance3D.new()
var detail := MeshInstance3D.new()
var solids := StaticBody3D.new()


func height(x: float, z: float) -> float:
	var coast := 1.0 - Vector2(x / 54.0, (z - 18.0) / 40.0).length()
	var bay := Vector2((x - 6.0) / 24.0, (z + 25.0) / 29.0).length() - 1.0
	var shore := minf(coast, bay * 0.76) + 0.035 * sin(x * 0.43 + z * 0.18)
	var hill := 8.0 + 2.1 * sin(x * 0.19 + z * 0.16) + 1.6 * cos(z * 0.29)
	return minf(shore * 17.0, hill) + 0.26 * sin(x * 0.9) * cos(z * 0.55)


func _ready() -> void:
	rng.seed = 155
	add_child(solids)
	_lighting()
	_land()
	_scenery()
	_horizon()
	_ocean()


func _ocean(extent := 900.0, lab_water := false, horizon := 370.) -> void:
	var ocean := PlaneMesh.new()
	ocean.size = Vector2(extent, extent)
	ocean.subdivide_width = 224
	ocean.subdivide_depth = 224
	waves.shader = preload("sea.gdshader")
	waves.set_shader_parameter("lab_water",lab_water)
	waves.set_shader_parameter("horizon",horizon)
	ocean.material = waves
	_show_mesh(ocean).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func quality(level: int) -> void:
	sun.shadow_enabled = level > 0
	sun.directional_shadow_max_distance = 75.0 if level == 2 else 39.0
	detail.visible = level == 2
	flowers.visible = level > 0


func _lighting() -> void:
	var sky := Sky.new()
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color("4488b5")
	gradient.sky_horizon_color = Color("ffe9c7")
	gradient.sky_curve = 0.17
	sky.sky_material = gradient
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b4cee1")
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_light_color = Color("bfd9de")
	env.fog_density = 0.0032
	env.fog_sky_affect = 0.08
	var atmosphere := WorldEnvironment.new()
	atmosphere.environment = env
	add_child(atmosphere)
	sun.rotation_degrees = Vector3(-40, -38, 0)
	sun.light_color = Color("ffdfae")
	sun.light_energy = 0.85 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 1.32
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)


func _show_mesh(mesh: Mesh, node := MeshInstance3D.new()) -> MeshInstance3D:
	node.mesh = mesh
	add_child(node)
	return node


func _land() -> void:
	var land := Facets.new()
	for x in range(-60, 60):
		for z in range(-29, 63):
			var a := Vector3(x, height(x,z), z)
			var b := Vector3(x+1, height(x+1,z), z)
			var c := Vector3(x+1, height(x+1,z+1), z+1)
			var d := Vector3(x, height(x,z+1), z+1)
			var h := (a.y + b.y + c.y + d.y) * 0.25
			var green := Color("8aaf57").lerp(Color("c2bc61"), 0.5 + 0.48*sin(x*0.23+z*0.47))
			var tint := Color("eac78d").lerp(green, smoothstep(1.0, 2.45, h))
			land.tri(a,b,c,tint)
			land.tri(a,c,d,tint)
	var mesh := land.mesh()
	_show_mesh(mesh)
	_collider(mesh.create_trimesh_shape(), Vector3.ZERO)


func _collider(shape: Shape3D, center: Vector3) -> void:
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = center
	solids.add_child(collider)


func _scenery() -> void:
	var grove := Facets.new()
	var meadow := Facets.new()
	var extra := Facets.new()
	var blooms := Facets.new()
	for i in 600:
		var x := rng.randf_range(-52,52)
		var z := rng.randf_range(-19,56)
		var p := Vector3(x,height(x,z),z)
		if p.y < -1.2 or Vector2(x,z).distance_to(SPAWN) < 7.0:
			continue
		if i < 260 and p.y > 1.55 and absf(x) > 6.0 + 2.0*sin(z):
			_tree(grove,p,rng.randf_range(4.0,12.0))
		elif p.y < 1.6 or i % 7 == 0:
			_rock(grove,p,rng.randf_range(0.32,1.65))
	_tree(grove,Vector3(-6,height(-6,9),9),8.5)
	_tree(grove,Vector3(7,height(7,7),7),6.8)
	for i in 17000:
		var x := rng.randf_range(-47,47)
		var z := rng.randf_range(-15,51)
		var p := Vector3(x,height(x,z)-0.11,z)
		if p.y < 1.2 or absf(x - 1.5*sin(z*0.4)) < 1.0:
			continue
		var batch := meadow if i < 9000 else extra
		var tint := Color("628841").lerp(Color("d6c95e"),rng.randf())
		var size := rng.randf_range(0.23,0.58)
		for blade in 4:
			var side := Vector3.RIGHT.rotated(Vector3.UP, rng.randf()*TAU)
			batch.tri(p-side*0.07,p+side*0.07,p+Vector3.UP*size+side*0.23,tint)
		if i % 7 == 0:
			var color := Color("fff5ce") if i % 3 else Color("cf99ee")
			for j in 3:
				var tip := p + Vector3(rng.randf_range(-0.25,0.25),size,rng.randf_range(-0.25,0.25))
				blooms.tri(p, p+Vector3.RIGHT*0.025,tip,Color("507042"))
				_cone(blooms,tip,0.072,0.086,color,5)
	_show_mesh(grove.mesh())
	for node: MeshInstance3D in [_show_mesh(meadow.mesh()),_show_mesh(extra.mesh(),detail),_show_mesh(blooms.mesh(),flowers)]:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _cone(batch: Facets, p: Vector3, radius: float, length: float, tint: Color, sides: int) -> void:
	var rim := PackedVector3Array()
	for i in sides:
		var spoke := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/sides)
		rim.append(p+spoke*radius*rng.randf_range(0.78,1.17)+Vector3.UP*radius*rng.randf_range(-0.22,0.22))
	for i in sides:
		batch.tri(rim[i],rim[i-1],p+Vector3.UP*length,tint)


func _tree(batch: Facets,p: Vector3,h: float) -> void:
	var trunk := CylinderShape3D.new()
	trunk.radius = h*0.027
	trunk.height = h*0.8
	_collider(trunk,p+Vector3.UP*trunk.height*0.5)
	_cone(batch,p-Vector3.UP*0.55,h*0.039,h,Color("744934"),7)
	var green := Color("164941").lerp(Color("42704b"),rng.randf())
	var width := h*rng.randf_range(0.13,0.22)
	for layer in 6:
		var t := layer/6.0
		_cone(batch,p+Vector3.UP*h*(0.23+0.64*t),width*(1.0-0.7*t),h*(0.35-0.13*t),green.lightened(t*0.13),11)


func _rock(batch: Facets,p: Vector3,r: float) -> void:
	var sphere := SphereShape3D.new()
	sphere.radius = r*0.82
	_collider(sphere,p)
	var tint := Color("535461").lerp(Color("968a7b"),rng.randf())
	var rim := PackedVector3Array()
	for i in 8:
		rim.append(Vector3.RIGHT.rotated(Vector3.UP,TAU*i/8.0)*r*rng.randf_range(0.8,1.17))
	var top := p+Vector3.UP*r*0.81
	for i in 8:
		var a := p+rim[i]
		var b := p+rim[i-1]
		var c := top+rim[i]*0.56
		var d := top+rim[i-1]*0.56
		batch.tri(a,b,c,tint)
		batch.tri(c,b,d,tint)
		batch.tri(c,d,top+Vector3.UP*r*0.12,tint)
		batch.tri(b,a,p-Vector3.UP*r,tint)


func _horizon() -> void:
	var hills := Facets.new()
	for layer in 3:
		var last := Vector3.ZERO
		for i in 241:
			var angle := TAU*i/240.0
			var p := Vector3.RIGHT.rotated(Vector3.UP,angle)*(130+layer*95)
			p.y = 5+layer*14+sin(angle*7+layer)*11+cos(angle*13)*5+rng.randf_range(-2,2)
			var tint := Color("356366").lerp(Color("8392b0"),layer*0.36)
			if i > 0:
				hills.tri(last,p,p-Vector3.UP*120,tint)
				hills.tri(last,p-Vector3.UP*120,last-Vector3.UP*120,tint)
			last = p
	_show_mesh(hills.mesh()).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
