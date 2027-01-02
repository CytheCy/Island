extends RefCounted
## One instance per visit. Voxel Tools copies uniforms into per-block materials.
## Keep the live controls in a single shared texture across those copies.
const Mainland = preload("mainland.gd")
const Styles = preload("styles.gd")
var terrain: Node
var baseline: ShaderMaterial
const Surfaces = preload("ground/surfaces.gd")
var surfaces := Surfaces.new()
var classic := ShaderMaterial.new()
var ground := classic
var previous_ground := false
var graphics_quality := 1
var material_level := -1
var table := Image.create_empty(41,1,false,Image.FORMAT_RGBAF)
var live := ImageTexture.create_from_image(table)
var env: Environment
var reference: Environment
var light := {}
var sky := ShaderMaterial.new()
var style := 0
var material_only := false
var values := Styles.defaults()
var sky_resource := Sky.new()


func _init(node: Node) -> void:
	terrain = node
	baseline = terrain.volume.material
	env = terrain.get_world_3d().environment
	reference = env.duplicate()
	for key: String in ["light_color","light_energy","shadow_opacity","shadow_blur"]:
		light[key] = terrain.sun.get(key)
	ground.shader = preload("land.gdshader")
	for key: String in ["geology","hydrology","damp"]:
		ground.set_shader_parameter(key,baseline.get_shader_parameter(key))
	var plan: RefCounted = terrain.config.plan
	if plan.version>=3:
		ground.set_shader_parameter("rain",_map(plan.moisture,Image.FORMAT_R8))
	terrain.waves.set_shader_parameter("seabed",_map(plan.heights.to_byte_array(),Image.FORMAT_RF))
	var grain := _grain()
	ground.set_shader_parameter("grain",grain)
	terrain.waves.set_shader_parameter("surface_grain",grain)
	ground.set_shader_parameter("swatches",live)
	sky.shader = preload("sky.gdshader")
	sky.set_shader_parameter("grain",grain)
	sky.set_shader_parameter("ridges",ImageTexture.create_from_image(Mainland.profile(terrain.config.derive("art/mainland"))))
	sky_resource.sky_material = sky
	sky_resource.radiance_size = Sky.RADIANCE_SIZE_64
	table.set_pixel(40,0,Color(1,1,1,1))
	surfaces.setup(terrain,classic,table)


func _map(bytes: PackedByteArray, format: Image.Format) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(512,512,false,format,bytes))


func _grain() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4107
	var bytes := PackedByteArray()
	bytes.resize(256*256*4)
	for i in 256*256:
		bytes.encode_u32(i*4,rng.randi())
	var img := Image.create_from_data(256,256,false,Image.FORMAT_RGBA8,bytes)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func select(index: int, settings := {}) -> void:
	style = index
	values = Styles.defaults(index).merged(settings,true)
	apply()


func detailed() -> bool:
	return style==Styles.SALISH and not previous_ground and surfaces.complete


func quality() -> int:
	return mini(material_level if material_level>=0 else graphics_quality,int(values.Quality))


func apply() -> void:
	ground = surfaces.material if detailed() else classic
	if style:
		var colors := Styles.swatches(Styles.LAND[style])
		var air := Styles.swatches(Styles.AIR[style])
		var l: Array = Styles.LIGHT[style]
		if style==Styles.SALISH:
			table.set_pixel(17,0,Color(values["Natural color"],values["Geometric detail"],values["Painterly variation"],values["Grass saturation"]))
			table.set_pixel(18,0,Color(values["Dry grass"],values["Rock warmth"],values["Soil contrast"],values["Sand warmth"]))
			air[0] = Vector3(.21,.36,.41).lerp(air[0],values["Ocean depth color"])
			Mainland.configure(sky,values)
			sky.set_shader_parameter("sea_mist",air[6])
			terrain.waves.set_shader_parameter("sky_edge",air[5])
		for i in colors.size():
			table.set_pixel(i,0,Color(colors[i].x,colors[i].y,colors[i].z))
		table.set_pixel(13,0,Color(style,l[0]*values.Faceting,l[1]*values.Saturation,l[2]*values.Contrast))
		table.set_pixel(14,0,Color(values.Brightness,values["Regional variation"],values["Local variation"],values["Surface detail"]))
		table.set_pixel(15,0,Color(values["Detail scale"],values["Rock variation"],values["Grass variation"],values["Soil variation"]))
		table.set_pixel(16,0,Color(values.Quality,l[3],0.0,0.0))
		if detailed():
			table.set_pixel(16,0,Color(quality(),values.Roughness,values["Moisture influence"],values["Transition width"]))
			table.set_pixel(19,0,Color(values["Surface relief"],0.,0.,0.))
		live.update(table)
		for water: ShaderMaterial in [terrain.waves,terrain.freshwater.material if terrain.freshwater else null]:
			if water:
				water.set_shader_parameter("water_colors",air.slice(0,4))
				water.set_shader_parameter("chroma",values["Water color"])
				water.set_shader_parameter("mist",Vector3(.78,.85,.81) if material_only else air[6])
	if terrain.freshwater:
		terrain.freshwater.material.set_shader_parameter("styled",style!=0)
	terrain.waves.set_shader_parameter("salish",style==Styles.SALISH)
	terrain.waves.set_shader_parameter("join_sky",style==Styles.SALISH and not material_only)
	terrain.waves.set_shader_parameter("styled",style!=0)
	var target := baseline if style==0 else ground
	if terrain.volume.material!=target:
		terrain.volume.material = target
	_lighting()


func _lighting() -> void:
	var sun: DirectionalLight3D = terrain.sun
	var salish := style==Styles.SALISH and not material_only
	env.fog_sky_affect = 0. if salish else reference.fog_sky_affect
	sky.set_shader_parameter("salish",salish)
	if material_only or not style:
		env.sky = reference.sky
		for key: String in ["ambient_light_color","ambient_light_energy","fog_density","fog_light_color"]:
			env.set(key,reference.get(key))
		for key: String in light:
			sun.set(key,light[key])
		return
	var air: PackedStringArray = Styles.AIR[style].split(" ")
	var l: Array = Styles.LIGHT[style]
	sun.light_color = Color.WHITE.lerp(Color(air[8]),values["Sun warmth"])
	sun.light_energy = l[5]
	sun.shadow_opacity = minf(1.,l[7]*values["Shadow intensity"])
	sun.shadow_blur = l[8]
	env.ambient_light_color = Color(air[7])
	env.ambient_light_energy = l[4]*values["Ambient light"]
	env.fog_density = l[6]*values["Fog density"]
	env.fog_light_color = Color(air[6])+Color(.12,.02,-.13,0)*(values["Haze warmth"]-1.)
	sky.set_shader_parameter("zenith",Color(air[4]))
	sky.set_shader_parameter("horizon",Color(air[5]))
	sky.set_shader_parameter("grouping",.68 if style==2 else (.38 if style==4 else .1))
	env.sky = sky_resource
