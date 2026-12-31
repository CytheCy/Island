extends SceneTree
const Island = preload("../island/character.gd")
const Recipes = preload("../island/recipes.gd")
const PATH := "user://export.json"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if "examples" in args:
		for key in [845301,845310,845322,845339,845377,845395,845530,845571,845643]:
			var example := Recipes.read("res://docs/character/salish-%d.json"%key)
			assert(example and example.seed==key)
			var replay := Island.new()
			replay.coast_seed = example.domains[0]
			replay.geo_seed = example.domains[1]
			replay.hydro_seed = example.domains[2]
			replay.character_seed = example.domains[3]
			assert(replay.generate(key,example.settings))
			assert(replay.access.primary==example.site)
			assert(replay.chart.get_data().hex_encode().sha256_text()==example.chart)
			print("EXAMPLE ",key," ",replay.description)
		print("EXAMPLES PASS")
	elif "read" in args:
		var saved := Recipes.read(PATH)
		assert(saved and saved.locks[0] and saved.name=="Skerry")
		var plan := Island.new()
		plan.coast_seed = saved.domains[0]
		plan.geo_seed = saved.domains[1]
		plan.hydro_seed = saved.domains[2]
		plan.character_seed = saved.domains[3]
		assert(plan.generate(saved.seed,saved.settings))
		assert(plan.chart.get_data().hex_encode().sha256_text()==saved.chart)
		var file := FileAccess.open("user://expected",FileAccess.READ)
		assert(file.get_buffer(1048576)==plan.heights.to_byte_array())
		assert(file.get_var()==plan.water.quads)
		print("RECIPE READ PASS")
	elif "write" in args:
		var plan := Island.new()
		plan.hydro_seed = 158
		assert(plan.generate(155))
		var flags := []
		flags.resize(38)
		flags.fill(false)
		flags[0] = true
		var r := Recipes.make(plan,"Skerry",flags,0)
		assert(Recipes.save(r,PATH))
		var file := FileAccess.open("user://expected",FileAccess.WRITE)
		file.store_buffer(plan.heights.to_byte_array())
		file.store_var(plan.water.quads)
		for pair: Array in [["version",6],["settings",[INF]],["locks",[]],["site",-1],["seed",1.1],["thumbnail","bad"]]:
			var bad := r.duplicate()
			bad[pair[0]] = pair[1]
			assert(not Recipes.valid(bad))
		print("RECIPE WRITE PASS")
	else:
		check()
	quit()


func check() -> void:
	legacy_maps()
	var initial := Island.new()
	assert(initial.generate(158))
	assert(initial.ponds[0].type=="lake" and initial.ponds[0].cells.size()>=157)
	assert(initial.access.wet>500 and initial.route.size()>1)
	assert(initial.query(initial.harbors[0].shore).has("regional_hardness"))
	assert(initial.access.routes.Summit.length>0)
	for i in range(14,23):
		assert(initial.render(i).get_size()==Vector2i(512,512))
	assert(not Island.new().generate(1,[0]))
	var invalid := initial.settings.duplicate()
	invalid[33] = NAN
	assert(not Island.new().generate(1,invalid))
	var again := Island.new()
	assert(again.generate(158,initial.settings))
	assert(again.land==initial.land and again.district==initial.district and again.heights==initial.heights)
	assert(again.access.routes==initial.access.routes and again.info==initial.info)
	assert(again.water.quads==initial.water.quads)
	again.compact()
	again.expand()
	assert(again.water.quads==initial.water.quads)
	var weak: WeakRef = weakref(again)
	again = null
	assert(not weak.get_ref())
	initial.chart.save_png("res://benchmarks/character/same.png")
	for variant in ["geo","water"]:
		for j in [-887,433,1407]:
			var p := Island.new()
			p.reuse = initial
			if variant=="geo":
				p.geo_seed = j
			else:
				p.hydro_seed = j
			assert(p.generate(158))
			assert(p.land==initial.land and p.heights!=initial.heights)
			assert((p.mountain==initial.mountain)==(variant=="water"))
			assert(p.rain!=initial.rain)
			p.chart.save_png("res://benchmarks/character/%s%d.png"%[variant,j])
	var dry := Island.new()
	assert(dry.generate(160))
	assert(not dry.ponds and dry.water.area==0 and dry.access.villages>0)
	for level in [.4,.5,.6]:
		var config := initial.settings.duplicate()
		config[7] = level
		var p := Island.new()
		p.reuse = initial
		assert(p.generate(158,config))
		assert(absf(p.info.summit.y-1.-(78.+122.*level))<.01)
		print("ADJACENT ",level," ",p.info.summit)
	var stop := Island.new()
	stop.cancelled = true
	assert(not stop.generate(0))
	print("CHARACTER PASS")


# SHA-256 of the archived Stage 3B and 3C surveys on the pinned Linux build.
# Each payload follows its survey writer's original layer order.
func legacy_maps() -> void:
	var fingerprints := [
		"ea8a295a81ee74aecb5c97fb4f5d9f286d53fac3a089a09ce013ce9d784cca32",
		"87d33b9ba73c09adfde511022fdedbfa41ac76744e3d0aeb92c75347ca58358f",
		"0d97817995eac8b56888753a2b09ed2e1a7a62c0c5bc0de8e2e9a93461ae86fc"]
	for p: RefCounted in [preload("../island/plan.gd").new(),preload("../island/geology.gd").new(),preload("../island/hydrology.gd").new()]:
		assert(p.generate(845301))
		var floats := [p.heights]
		var masks := []
		match p.version:
			2:
				floats.append_array([p.grade,p.soil,p.distance])
				masks = [p.land,p.mountain,p.valley,p.ridge]
			3:
				floats.append_array([p.soil,p.distance,p.fresh_distance,p.stream_distance])
				masks = [p.land,p.wetland,p.moisture]
		var hash_state := HashingContext.new()
		assert(hash_state.start(HashingContext.HASH_SHA256)==OK)
		for field: PackedFloat32Array in floats:
			assert(hash_state.update(field.to_byte_array())==OK)
		for field: PackedByteArray in masks:
			assert(hash_state.update(field)==OK)
		assert(hash_state.finish().hex_encode()==fingerprints[p.version-1])
		print("LEGACY MAP PASS ",p.version)
