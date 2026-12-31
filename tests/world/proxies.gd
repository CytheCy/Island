extends Node3D
## Camera-facing load fixture in local meters. No scene or physical data is saved.
var cfg: Dictionary
var rng := RandomNumberGenerator.new()
var movers: Array[Node3D] = []
var starts := PackedVector3Array()
var speeds := PackedFloat32Array()
var rigs: Array[Skeleton3D] = []
var poses := 0
var last_pose := -1
var updates := 0


func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat


func _box(size: Vector3, color: Color) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color)
	return mesh


func _one(mesh: Mesh, p: Vector3, parent: Node3D) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = p
	item.cast_shadow = cfg.shadows
	parent.add_child(item)
	return item


func _batch(mesh: Mesh, positions: PackedVector3Array, shadows: bool) -> void:
	if positions.is_empty():
		return
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = positions.size()
	for i in positions.size():
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.UP,i*2.4),positions[i]))
	var item := MultiMeshInstance3D.new()
	item.multimesh = batch
	item.cast_shadow = int(shadows and cfg.shadows)
	add_child(item)


func _canopy(near: bool) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = 2.
	mesh.height = 6.
	mesh.radial_segments = 24 if near else 8
	mesh.rings = 14 if near else 4
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """shader_type spatial;
	render_mode cull_disabled;
	void vertex(){VERTEX.x+=.08*sin(TIME+VERTEX.y+MODEL_MATRIX[3].x);}
	void fragment(){
		float a=sin(UV.x*122.0)*cos(UV.y*71.0);
		ALBEDO=vec3(.12,.28,.14)+.04*a;
		%s
	}"""%("if(a<-.15){discard;}" if cfg.cutout else "")
	mesh.material = mat
	return mesh


func _forest(spread: float) -> void:
	var trunks := PackedVector3Array()
	var near := PackedVector3Array()
	var far := PackedVector3Array()
	for i in int(cfg.foliage):
		var d := rng.randf_range(9,125)*spread
		var p := Vector3(rng.randf_range(-.85,.85)*d,0,-d)
		if cfg.buildings and absf(p.x)<22:
			p.x += 25*signf(p.x)
		trunks.append(p+Vector3.UP*3)
		var crowns := near if d<38 else far
		crowns.append(p+Vector3.UP*7)
	var stem := CylinderMesh.new()
	stem.top_radius = .14
	stem.bottom_radius = .35
	stem.height = 6.
	stem.radial_segments = 8
	stem.material = _material(Color("735440"))
	_batch(stem,trunks,true)
	_batch(_canopy(true),near,true)
	_batch(_canopy(false),far,false)
	var grass := PackedVector3Array()
	for i in int(cfg.ground):
		grass.append(Vector3(rng.randf_range(-25,25),.2,-rng.randf_range(3,50))*spread)
	_batch(_box(Vector3(.14,.5,.17),Color("96ad5a")),grass,false)


func _village(spread: float) -> void:
	var wall := _box(Vector3(7,5,7),Color("dfc49b"))
	wall.subdivide_width = 10
	wall.subdivide_height = 8
	wall.subdivide_depth = 10
	var roof := _box(Vector3(8,.6,8),Color("804439"))
	var glass := _box(Vector3(.15,1.5,1.6),Color("528090"))
	for i in int(cfg.buildings):
		var side := 1 if i%2 else -1
		var p := Vector3(side*(12+(i/2)%4*10),0,-14-i/8*11)*spread
		_one(wall,p+Vector3.UP*2.5,self)
		_one(roof,p+Vector3.UP*5.3,self)
		for j in 3:
			_one(glass,p+Vector3(-side*3.5,2,j*2-2),self)
	if cfg.interior:
		var panel := _box(Vector3(.16,3.5,14),Color("c6a983"))
		for x: int in [-7,-3,3,7]:
			_one(panel,Vector3(x,1.75,-5),self)
		_one(_box(Vector3(14,.25,14),Color("e7dcc6")),Vector3(0,3.6,-5),self)
		var prop := _box(Vector3(.43,.55,.35),Color("b47848"))
		for i in int(cfg.interior):
			var p := Vector3(rng.randf_range(-6.8,6.8),.28,-rng.randf_range(2,12))
			if absf(p.x)<1.2:
				p.x += 1.5*signf(p.x)
			_one(prop,p,self)
	for i in int(cfg.lights):
		var light := OmniLight3D.new()
		light.position = Vector3(2*(i%2)-1,2.8,-3-i/2*4)
		light.omni_range = 6.
		light.shadow_enabled = cfg.shadows and i==0
		add_child(light)


func _character() -> ArrayMesh:
	var capsule := CapsuleMesh.new()
	capsule.height = 1.75
	capsule.radius = .32
	capsule.radial_segments = 32
	capsule.rings = 16
	var arrays := capsule.get_mesh_arrays()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		bones.append_array(PackedInt32Array([0,1,0,0]))
		var w := smoothstep(-.3,.3,vertex.y)
		weights.append_array(PackedFloat32Array([1.-w,w,0,0]))
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,_material(Color("d58654")))
	return mesh


func _population(spread: float) -> void:
	var meshes := [_character(),_box(Vector3(.55,.65,1.1),Color("994b31")),
		_box(Vector3(.6,1,.6),Color("efcf71")),_box(Vector3(1.8,1.5,4),Color("567fa4")),
		_box(Vector3(3,1.7,8),Color("f8f2df"))]
	var counts := [cfg.people,cfg.herd,cfg.machines,cfg.traffic,cfg.vessels]
	for group in counts.size():
		for j in int(counts[group]):
			var p := Vector3(rng.randf_range(-7,7),[.9,.34,.5,.76,.3][group],-rng.randf_range(5,38))*spread
			p.y /= spread
			if group==4:
				p.z -= 50
			if cfg.interior and group==0:
				p = Vector3(rng.randf_range(-2,2),.9,-rng.randf_range(3,11))
			var actor: Node3D
			if group==0 and cfg.skin:
				var rig := Skeleton3D.new()
				rig.add_bone("base")
				rig.add_bone("upper")
				rig.set_bone_parent(1,0)
				add_child(rig)
				rig.position = p
				var body := _one(meshes[group],Vector3.ZERO,rig)
				body.skeleton = NodePath("..")
				body.skin = rig.create_skin_from_rest_transforms()
				rigs.append(rig)
				actor = rig
			else:
				actor = _one(meshes[group],p,self)
			movers.append(actor)
			starts.append(p)
			speeds.append([1.4,2.,2.5,8.,4.][group])


func setup(options: Dictionary) -> void:
	cfg = options
	rng.seed = 158
	var spread := 100./float(cfg.density)
	if cfg.platform or cfg.foliage or cfg.ground or cfg.buildings or cfg.interior:
		_one(_box(Vector3(120,.12,140),Color("8e9a6b")),Vector3(0,-.06,-64),self)
	_forest(spread)
	_village(spread)
	_population(spread)


func animate(ms: int) -> void:
	var t := ms*.001
	if cfg.moving:
		for i in movers.size():
			movers[i].position.x = starts[i].x+sin(t*speeds[i]*.25+i)*4.
			updates += 1
	var frame := floori(t*float(cfg.animation))
	if cfg.animation and frame!=last_pose:
		for i in rigs.size():
			rigs[i].set_bone_pose_rotation(1,Quaternion(Vector3.FORWARD,.22*sin(t*5+i)))
			poses += 1
		last_pose = frame
