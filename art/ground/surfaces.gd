extends RefCounted
## Visual parameters only. Nothing here is serialized into a world.
const Grid = preload("../../island/water_grid.gd")
const PATH := "res://art/ground/"
# Secondary pigment, roughness, size multiplier, density, moisture response,
# relief. Primary pigments remain the calibrated Salish LAND row.
const PROFILES := [
	["000000",1.,1.,0.,0.,0.],
	["96aa63",.95,1.,1.,.6,.25],
	["906e50",.94,1.,1.,1.,.42],
	["ba956d",.92,1.12,.97,.82,.5],
	["87817b",.87,1.24,.82,.91,.35],
	["8f9090",.91,.9,.86,1.,.29],
	["646d79",.89,1.,1.,.9,1.],
	["afa798",.93,1.23,.86,.58,.53],
	["787e88",.9,1.4,.73,.46,.42],
	["555865",.87,1.5,.65,.36,.4]
]
const MODES := ["Island","Grass","Earth","Beach","Shingle","Stream","Woodland"]
const NAMES := [
	[],["Young meadow","Mature grass","Straw hillside","Marsh"],
	["Topsoil","Subsoil","Clay","Compacted earth"],
	["Cove sand","Shell sand","Cool gray sand","Saturated sand"],
	["Fine gravel","Mixed shingle","Beach pebbles","Wet gravel"],
	["Seasonal silt","Damp clay","River gravel","Organic margin"],
	["Moss","Evergreen needles","Leaf litter","Bark and roots"]
]
const IDS := [[],[1,1,1,1],[2,3,4,2],[5,5,5,5],[6,6,6,6],[5,4,6,2],[2,2,2,2]]
var material := ShaderMaterial.new()
var water: Node
var support: Image
var texture: ImageTexture
var region: Image
var complete := true


static func mask(name: String) -> Texture2D:
	var path := PATH+name+".png"
	var img: Image
	if FileAccess.file_exists(path):
		img = Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:
			return null
	elif ResourceLoader.exists(path):
		img = (load(path) as Texture2D).get_image()
	if not img or img.is_empty() or img.get_width()!=(512 if name=="wash" else 1024) or img.get_height()!=img.get_width():
		return null
	if img.is_compressed() and img.decompress()!=OK:
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func setup(terrain: Node, source: ShaderMaterial, table: Image) -> void:
	var start := Time.get_ticks_usec()
	material.shader = preload("surface.gdshader")
	# This material is exclusive to Salish. Keep live tuning in swatches
	# across per-block copies, but bind the fixed pigments just once.
	const Styles = preload("../styles.gd")
	material.set_shader_parameter("pigments",Styles.swatches(Styles.LAND[Styles.SALISH]))
	for key: String in ["geology","hydrology","damp","swatches"]:
		material.set_shader_parameter(key,source.get_shader_parameter(key))
	for key: String in ["marks","shingle","wash","duff"]:
		var layer := mask(key)
		if not layer:
			complete = false
			push_warning("Missing ground mask "+key+" · using 4A.1")
			return
		material.set_shader_parameter(key,layer)
	for i in PROFILES.size():
		var row: Array = PROFILES[i]
		var color := Color(row[0])
		color.a = row[1]
		table.set_pixel(20+i,0,color)
		table.set_pixel(30+i,0,Color(row[2],row[3],row[4],row[5]))
	var plan: RefCounted = terrain.config.plan
	terrain.preparation.masks = Time.get_ticks_usec()-start
	start = Time.get_ticks_usec()
	region = _regional(plan)
	material.set_shader_parameter("region",ImageTexture.create_from_image(region))
	material.set_shader_parameter("altitude",terrain.waves.get_shader_parameter("seabed"))
	water = terrain.freshwater
	if water:
		var data := PackedByteArray()
		data.resize(2048*2048)
		for k: int in water.grid.quads:
			if not water.hidden.has(k):
				data[k] = 255
		support = Image.create_from_data(2048,2048,false,Image.FORMAT_R8,data)
		texture = ImageTexture.create_from_image(support)
		material.set_shader_parameter("support",texture)
		# Runs after Freshwater.invalidate, including undo and redo.
		terrain.editor.changed.connect(refresh)
	terrain.preparation.surface_maps = Time.get_ticks_usec()-start


static func _regional(plan: RefCounted) -> Image:
	var data := PackedByteArray()
	data.resize(512*512*4)
	var moisture: PackedByteArray = plan.moisture if plan.version>=3 else PackedByteArray()
	var district: PackedByteArray = plan.district if plan.version>=4 else PackedByteArray()
	var exposure: PackedByteArray = plan.exposure
	for i in 512*512:
		data[4*i] = 120 if moisture.is_empty() else moisture[i]
		data[4*i+1] = exposure[i]
		data[4*i+2] = 128 if district.is_empty() else district[i]
	for harbor: Dictionary in plan.harbors:
		var center: Vector2 = harbor.water/8.+Vector2(256,256)
		for z in range(maxi(0,int(center.y)-16),mini(512,int(center.y)+17)):
			for x in range(maxi(0,int(center.x)-16),mini(512,int(center.x)+17)):
				var index := (z*512+x)*4+3
				data[index] = maxi(data[index],roundi(255.*harbor.score*(1.-center.distance_to(Vector2(x,z))/16.)))
	return Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,data)


func refresh(area: AABB) -> void:
	var dirty := false
	for z in range(floori(area.position.z*.5)-1,ceili(area.end.z*.5)+1):
		for x in range(floori(area.position.x*.5)-1,ceili(area.end.x*.5)+1):
			var k := Grid.key(Vector2(x,z)*2)
			if not water.grid.quads.has(k):
				continue
			var on := 0. if water.hidden.has(k) else 1.
			if support.get_pixel(k%2048,k>>11).r!=on:
				support.set_pixel(k%2048,k>>11,Color(on,0,0))
				dirty = true
	if dirty:
		texture.update(support)


static func sample(img: Image, p: Vector2) -> Color:
	var uv := (p/8.+Vector2(256,256)).clamp(Vector2.ZERO,Vector2(511,511))
	var x := int(uv.x)
	var z := int(uv.y)
	var right := mini(511,x+1)
	var bottom := mini(511,z+1)
	return img.get_pixel(x,z).lerp(img.get_pixel(right,z),uv.x-x).lerp(
		img.get_pixel(x,bottom).lerp(img.get_pixel(right,bottom),uv.x-x),uv.y-z)


static func classify(id: int, up: float, height: float, env: Color, grade: float, wet: float, fresh: bool) -> String:
	match id:
		1:
			if up<.48: return "Exposed earth"
			if wet>.55: return "Marsh ground"
			if env.r>.66: return "Damp grass"
			if height<10.: return "Coastal grass"
			if height>110.: return "Mountain grass"
			return "Dry pasture" if env.r<.36 else "Meadow"
		2: return "Damp humus" if fresh or env.r>.65 else "Topsoil"
		3: return "Weathered subsoil"
		4: return "Gray clay" if env.b>.58 else "Red clay"
		5,6:
			if height>6. or fresh:
				return "River gravel" if id==6 else "Fine sediment"
			if id==6: return "Exposed shingle" if env.g>.48 else "Pebble beach"
			if env.a>.22: return "Cove sand"
			return "Cool mineral sand" if env.g+grade>.59 else "Tan sand"
		7: return "Weathered stone"
		8: return "Slate"
		9: return "Bedrock"
	return "Air"
