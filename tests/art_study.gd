extends "art_route.gd"
const Views = preload("../art/views.gd")
const Presets = preload("../art/presets.gd")
const Mainland = preload("../art/mainland.gd")
const Enclosure = preload("../art/enclosure.gd")
const Styles = preload("../art/styles.gd")
const SERIES := {
	158:["Shore","Close","Meadow","Creek","Excavation","Summit","Overview"],
	845305:["Cliff","Rock","Ridge","Valley"],
	845306:["Wetland","Creek","Beach","Close"],
	845571:["Pond","Shore","Excavation","Overview"],
	155:["Valley","Pond","Meadow"],845310:["Dry","Cliff"],
	845530:["Harbor","Beach"],845643:["Summit","Close"]
}
var views: Views
var details := false
var graphics := DisplayServer.get_name()!="headless"


func _ready() -> void:
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	var mode := args[2]
	details = mode.begins_with("detail")
	game.options.set_value("game","Ground details",details or mode=="cycles")
	if mode not in ["native","ground_native","detail_native"] and DisplayServer.get_name()=="X11":
		get_window().unresizable = true
		assert(game.resolution()==Vector2i(1600,900))
	var selection := int(args[3])
	print("DISPLAY ",DisplayServer.get_name(),game.resolution()," sync ",DisplayServer.window_get_vsync_mode()," baseline ",memory())
	if mode=="check":
		_presets()
		_visual_contract()
	var seeds := [158]
	if mode in ["horizon","west"]:
		seeds = [selection] if selection else [158,845305,845530]
	if mode in ["sheets","salish"]:
		seeds = SERIES.keys() if not selection else [selection]
	if mode=="detail_rocks":
		seeds = [selection] if selection else [845305,845310,845306,845643,845571,158]
	if mode=="diagnose":
		seeds = [845305,845305]
	if mode=="native":
		seeds = [158,845305]
	if mode=="cycles":
		seeds = range(155,175)
	if mode=="relocation":
		seeds = [158,158,158,158]
	if mode in ["ground","details"]:
		seeds = [selection] if selection else SERIES.keys()+[157,160]
	if mode=="ground_native":
		seeds = [158,845530]
	var trial := 0
	for key: int in seeds:
		var plan := preload("../island/bedrock.gd").new() if mode in ["detail_rocks","detail_layers","detail_presets"] or OS.get_environment("ROCKS")=="1" else Island.new()
		assert(plan.generate(key))
		if mode=="check":
			var before := Time.get_ticks_usec()
			var cached := plan.water.terrain(plan)
			var cold := Time.get_ticks_usec()
			var rebuilt := plan.water.terrain(plan)
			print("HEIGHT GRID us ",cold-before," rebuilt ",Time.get_ticks_usec()-cold)
			assert(cached.to_byte_array()==rebuilt.to_byte_array())
		var world := World.new()
		world.use_plan(plan,"Art",plan.access.primary)
		if mode=="diagnose" and trial==1:
			world.facets = 0.
		if mode=="cycles":
			plan.compact()
			var before := Time.get_ticks_usec()
			plan.expand()
			print("EXPAND ",key," ",Time.get_ticks_usec()-before)
		var t := Time.get_ticks_usec()
		if mode=="switch" or mode=="ground_switch":
			game.options.set_value("game",game.STYLE_KEY,0)
		assert(game.production(world))
		terrain = game.lab
		var integrated := Time.get_ticks_usec()
		game.developer.open_art()
		art = game.developer.art_lab.art
		if mode=="diagnose" or OS.get_environment("ROCK_SHADER")=="0":
			art.table.set_pixel(40,0,Color(-1.,0.,0.,0.))
		if terrain.rocks and OS.get_environment("ROCK_DRAW")=="0":
			terrain.rocks.visible = false
		if mode=="check":
			assert(art.style==Styles.SALISH)
		game.developer.art_lab.choose(key%6 if mode=="cycles" else 0)
		# Preserve the original Salish capture and pacing commands.
		if mode in ["salish","horizon","west","ridgecost","pacing","switch"]:
			art.previous_ground = true
		var ready := Time.get_ticks_usec()
		while not terrain.volume.debug_get_mesh_block_count():
			await get_tree().process_frame
		var first := Time.get_ticks_usec()
		await settle()
		print("ENTRY ",key," us ",[integrated-t,ready-integrated,first-t,Time.get_ticks_usec()-t]," ",terrain.preparation," ",memory())
		assert(walker.is_on_floor() and walker.position.distance_to(plan.sites[world.site])<25.)
		assert(not terrain.freshwater.immersion(walker.position,cam.global_position).feet)
		if mode=="check":
			await _checks(world)
		elif mode=="relocation":
			await _seasonal(trial in [1,2])
			trial += 1
		elif mode!="cycles":
			game.developer.set_process(false)
			game.controls.hud.hide()
			walker.set_physics_process(false)
			cam.top_level = true
			views = Views.new(terrain)
			match mode:
				"detail_rocks":
					await _ground_plate(key,false)
					if key==158:
						var panel: Node = game.developer.art_lab
						for j in 11:
							panel._rock_view(j+1)
							await snap("../rocks/family-%02d"%j)
						panel._rock_control(2,"Variant")
						await snap("../rocks/specimen")
						panel._close_rocks()
						panel.camera.free()
						panel.camera = null
						cam.make_current()
				"diagnose":
					art.select(5)
					for label in ["Cliff","Rock"]:
						await _at(label)
						await _diagnose(label,trial)
					trial += 1
				"ground","ground_native","details":
					await _ground_plate(key,mode=="ground_native")
				"ground_cost","ground_motion","ground_features","detail_cost","detail_layers","detail_presets","detail_motion","detail_native","detail_stress":
					await _matched(mode)
					if mode=="detail_stress":
						await _capacity()
				"ground_switch":
					await _switches()
				"horizon":
					await _horizon()
				"west":
					await _west()
				"ridgecost":
					await _ridge_cost()
				"sheets","native","salish":
					var labels: Array = SERIES[key]
					if mode=="native":
						labels = ["Shore","Close"] if key==158 else ["Cliff"]
					for label: String in labels:
						var restrict := OS.get_environment("ART_VIEWS")
						if restrict and not label in restrict.split(","):
							continue
						assert(views.sites.has(label),label)
						await _sheet(label,mode=="native",mode=="salish")
				"pacing","motion","features","stalls":
					await _matched(mode)
				"switch":
					await _switches()
				_:
					assert(false,"Unknown study")
			cam.top_level = false
			cam.position = Vector3.UP*1.65
			cam.rotation = Vector3.ZERO
			cam.near = .06
		var mask_ref: WeakRef = weakref(art.surfaces.texture)
		var old: WeakRef = weakref(game.developer.art_lab.art)
		art = null
		views = null
		game.home()
		for i in 240:
			await get_tree().process_frame
			if i>12 and VoxelEngine.get_stats().tasks.values().max()==0 and not VoxelEngine.get_stats().memory_pools.voxel_used:
				break
		print("EXIT ",key," ",memory()," ",OS.get_static_memory_usage())
		assert(not old.get_ref() and not mask_ref.get_ref())
		assert(not VoxelEngine.get_stats().memory_pools.voxel_used and not VoxelEngine.get_stats().tasks.values().max())
	print("END ",memory(),VoxelEngine.get_stats())
	get_tree().quit()


func _at(label: String) -> void:
	views.place(label,cam,terrain)
	for i in 25:
		await get_tree().physics_frame
	var quiet := 0
	while quiet<18:
		await get_tree().physics_frame
		quiet = quiet+1 if terrain.counts()[2]==0 else 0
	print("POSE ",terrain.config.key," ",label," ",cam.global_transform," ",cam.fov," ",terrain.viewer.view_distance," ",game.resolution())


func _sheet(label: String, native: bool, salish: bool) -> void:
	await _at(label)
	if label=="Excavation":
		for depth: float in [.75,3.1,5.]:
			assert(terrain.editor.apply("dig",views.excavation-Vector3.UP*depth,3.))
			await settle()
		await _at(label)
	var transform := cam.global_transform
	var mesh_count: int = terrain.counts()[0]
	for lighting: String in (["native"] if native else ["full","material"]):
		art.material_only = lighting=="material"
		for style: int in ([0,1,4,5,3,2] if salish else range(5)):
			art.select(style)
			if label=="Overview":
				art.env.fog_density = .00005
			if terrain.counts()[2]:
				await _at(label)
			assert(cam.global_transform==transform and terrain.counts()[0]==mesh_count and not terrain.counts()[2])
			if salish and label=="Excavation" and terrain.config.key==845571 and style==5:
				await get_tree().physics_frame
				await get_tree().physics_frame
				assert(game.developer.enclosure.active)
			await snap(("../salish/" if salish else "")+"%s-%d-%s-%d"%[lighting,terrain.config.key,label,style])


func _switches() -> void:
	await _at("Shore")
	var cpu: Array[float] = []
	var draws: Array[float] = []
	print("SWITCH BEGIN ",memory()," ",OS.get_static_memory_usage())
	for i in 106:
		await get_tree().process_frame
		var start := Time.get_ticks_usec()
		art.select((i+5)%6)
		var submission := Time.get_ticks_usec()-start
		await RenderingServer.frame_post_draw
		var duration := Time.get_ticks_usec()-start
		if i>=6:
			cpu.append(submission*.001)
			draws.append(duration*.001)
		if i<6 or i%10==5:
			print("SWITCH ",i+1," ",submission," ",duration," ",memory()," ",OS.get_static_memory_usage()," ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	cpu.sort()
	draws.sort()
	for series in [cpu,draws]:
		print("LATENCY ms ",[series[49],series[94],series[98],series[99]])


func _matched(mode: String) -> void:
	var compare := mode.begins_with("ground_") or details
	var film := mode in ["motion","ground_motion","detail_motion"]
	var labels := ["Close","Shore","Creek","Summit","Cliff"] if mode in ["pacing","ground_cost","detail_cost","detail_layers","detail_presets","detail_native"] else ["Close"]
	if mode=="stalls":
		labels = ["Close","Shore","Shore","Close","Shore"]
	var samples := [[],[],[],[],[],[]]
	var options := [["Quality",0],["Quality",1],["Quality",2],["Regional variation",0.],
		["Local variation",0.],["Surface detail",0.],["Faceting",0.],["Grass variation",0.],
		["Detail scale",.0625],["Detail scale",.125],["Detail scale",.25],["Detail scale",.5]]
	if mode=="features":
		for extra in range(samples.size(),options.size()):
			samples.append([])
	if compare:
		samples = [[],[]]
	if mode=="ground_features":
		samples = [[],[],[],[],[],[],[],[],[],[],[],[],[]]
	if details:
		art.select(5)
		if film or mode=="detail_stress":
			var eye := views._eye(terrain,_shore_point(false))
			views.sites["Sand"] = [eye,eye+Vector3(.1,-.62,-1),eye]
			labels = ["Sand","Close"] if film else ["Sand"]
		if not film:
			samples = [[],[],[],[]] if mode!="detail_stress" else [[],[],[],[],[],[],[]]
	if mode=="detail_presets":
		samples = [[],[],[]]
	var count := 144 if film and compare else (72 if film else 240)
	var order := range(samples.size())
	if mode=="detail_layers" and OS.get_environment("REVERSE_LAYERS")=="1":
		order.reverse()
	for label: String in labels:
		await _at(label)
		var base := cam.global_transform
		for i: int in order:
			cam.global_transform = base
			if details:
				if film:
					await _at(label)
				var q := 1 if film or i==0 or mode=="detail_stress" else i-1
				var settings := {}
				if mode=="detail_stress" and i>0:
					settings = {"Density":[0.,1.,2.,4.,10.,.67,.67][i],"Budget":[0,2500,5000,10000,20000,5000,5000][i],"Distance":24 if i==4 else 16,"Shadows":1 if i==5 else 0}
				if mode=="detail_presets":
					q = i
					game.options.set_value("game","Quality",q)
					game.apply()
					assert(art.quality()==q and terrain.rocks.quality==q)
				if mode=="detail_layers":
					q = 1
					art.table.set_pixel(40,0,Color(-1.,0.,0.,0.) if i==0 else Color.WHITE)
					art.live.update(art.table)
					terrain.rocks.visible = i>=2
					terrain.rocks.body.collision_layer = 4 if i==3 else 0
				if terrain.rocks:
					terrain.rocks.quality = q
					terrain.rocks.last = Vector3.INF
					print("BOULDERS ",terrain.rocks.metrics())
				terrain.details.configure(q,i>0 or mode in ["detail_layers","detail_presets"],settings)
				await _wait_details(4800 if mode=="detail_stress" and i==4 else 2400)
				print("PROFILE ",label," ",i,terrain.details.metrics()," ",memory())
			elif compare:
				art.previous_ground = i==0
				art.graphics_quality = 1
				if mode=="ground_features":
					art.graphics_quality = 0 if i==2 else (2 if i==3 else 1)
				art.select(5)
				if mode=="ground_features" and i==11:
					art.values["Geometric detail"] = 0.
					art.apply()
				elif mode=="ground_features" and i==12:
					# Test only. Pay the close sampling cost for all fragments,
					# retaining the same fade so image differences stay small.
					var always := Shader.new()
					always.code = art.ground.shader.code.replace("dist<32. && ","")
					assert(always.code!=art.ground.shader.code)
					var diagnostic: ShaderMaterial = art.ground.duplicate()
					diagnostic.shader = always
					for param: Dictionary in art.ground.shader.get_shader_uniform_list():
						diagnostic.set_shader_parameter(param.name,art.ground.get_shader_parameter(param.name))
					terrain.volume.material = diagnostic
				elif mode=="ground_features" and i>3:
					art.table.set_pixel(19,0,Color(1.,i-3,0.,0.))
					art.live.update(art.table)
			else:
				art.select((4 if i<8 else 3) if mode=="features" else i)
			if mode=="features":
				art.values[options[i][0]] = options[i][1]
				art.apply()
				print("VARIABLE ",i," ",options[i])
				await snap("feature-%02d"%i)
			for j in 50:
				await get_tree().process_frame
			var draws := 0.
			var triangles := 0.
			var times: Array[float] = []
			var start := Time.get_ticks_usec()
			var last := start
			for j in count:
				var angle := TAU*j/count
				cam.global_transform = base.translated_local(Vector3(.57*sin(angle),.035*sin(4.*angle),.4*cos(angle)))
				cam.rotate_y(.39*sin(angle))
				if mode in ["ground_motion","detail_motion"]:
					# Identical poses without camera collision feedback or animation drift.
					var t := j/24.
					cam.global_transform = base
					cam.global_position += Vector3(.47*t,.035*sin(t*11.),-1.6*t)
					cam.rotate_y(.23*sin(t*1.6)+.65*smoothstep(4.,4.35,t))
					cam.rotate_object_local(Vector3.RIGHT,-.47*sin(.54*t))
					if details:
						var walk := Vector3(.63,0,-2.75)
						if label=="Sand":
							walk = Vector3(-1.35,0,-2.48)
							cam.rotate_y(.56)
						var eye := base.origin+walk*t
						var hit: Dictionary = terrain.details.support._hit(eye)
						assert(hit)
						eye.y = hit.position.y+1.65+.035*sin(t*11.)
						cam.global_position = eye
						terrain.viewer.position = eye
				await get_tree().process_frame
				assert(mode=="detail_native" or game.resolution()==Vector2i(1600,900))
				var now := Time.get_ticks_usec()
				if mode=="stalls" and now-last>20000:
					print("SPIKE ",label," ",i," frame ",j," ms ",(now-last)*.001,
						" blocks ",terrain.counts()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
						" pipeline counts ",[Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW),
						Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE),Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)])
				times.append((now-last)*.001)
				last = now
				draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
				triangles += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
				if film:
					await RenderingServer.frame_post_draw
					assert(get_viewport().get_texture().get_image().save_jpg(ROOT+("../details/"+label+"-" if details else ("../ground/" if compare else ""))+"motion-%d-%03d.jpg"%[i,j],.95)==OK)
			print("COUNTERS ",label," ",i," ",draws/count," ",triangles/count," ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)," ",memory())
			if not film:
				report_phase(label+str(i),times,last-start)
				samples[i].append_array(times)
	if film:
		return
	for i in samples.size():
		var times: Array[float] = []
		times.assign(samples[i])
		report_phase("MATCHED "+str(i),times,roundi(times.reduce(func(s: float,v: float) -> float: return s+v,0.)*1000.))


func _presets() -> void:
	var library := Presets.new()
	var values := Styles.defaults()
	values["Regional variation"] = 1.4
	var item := {"name":"Morning","format":1,"style":3,"values":values}
	assert(library.store(item))
	assert(library.copy("Morning","Evening"))
	assert(library.copy("Evening","Dusk",true))
	assert(library.export_file("user://round.json",item))
	var data: Variant = Presets.read_json("user://round.json",Presets.MAX_BYTES)
	assert(Presets.valid(data) and data.values==values)
	library = Presets.new()
	library.load_library()
	assert(library.items.size()==2 and library.items.Dusk.values==values)
	for invalid: Variant in [null,[],{},{"script":"res://game/main.gd"}]:
		assert(not Presets.valid(invalid))
	for v: Variant in [NAN,INF,-1,8,.234,"code",[],null]:
		var bad := item.duplicate(true)
		bad.values.Faceting = v
		assert(not Presets.valid(bad))
	assert(not Presets.valid(Presets.read_json("user://round.json",12)))
	var salish := {"name":"Strait","format":1,"style":5,"values":Styles.defaults(5)}
	salish.values["Mainland bearing"] = 120.
	salish.values["Mainland visibility"] = 0.
	assert(library.store(salish) and library.export_file("user://salish.json",salish))
	var imported: Variant = Presets.read_json("user://salish.json",Presets.MAX_BYTES)
	assert(Presets.valid(imported) and imported.values==salish.values)
	library = Presets.new()
	library.load_library()
	assert(library.items.Strait.values==salish.values and library.items.Dusk.values==values)
	imported.values["Mainland span"] = 360.
	assert(not Presets.valid(imported))
	salish.values = values
	assert(not Presets.valid(salish))
	print("PRESETS PASS")


func _checks(world: World) -> void:
	var lab: CanvasLayer = game.developer.art_lab
	var cut := walker.position+Vector3.RIGHT*5.
	cut.y = terrain.queries.elevation(Vector2(cut.x,cut.z))-.42
	assert(terrain.editor.apply("dig",cut,1.5))
	await settle()
	assert(await terrain.save())
	var manifest: String = terrain.checkpoint.directory+"manifest"
	var digest := FileAccess.get_sha256(manifest)
	var p := walker.position
	var pose := cam.global_transform
	var bits: PackedByteArray = terrain.freshwater.bits.duplicate()
	var original: Dictionary = terrain.queries.point(cut,true)
	var after: Dictionary = terrain.queries.point(cut)
	assert(original.solid and not after.solid)
	var layer: Dictionary = terrain.queries.point(cut-Vector3.UP*2.)
	var meta := var_to_bytes(world.metadata())
	var surface: Dictionary = terrain.freshwater.sample(Vector2(world.plan.views.Pond.x,world.plan.views.Pond.z))
	var meshes: int = terrain.counts()[0]
	var baseline: ShaderMaterial = art.baseline
	var initial := art.env.sky
	var geographic: PackedByteArray = world.plan.heights.to_byte_array()
	lab.choose(5)
	assert(art.sky.get_shader_parameter("east_axis").is_equal_approx(Vector2.RIGHT))
	assert(is_equal_approx(art.sky.get_shader_parameter("span"),deg_to_rad(96)))
	assert(is_equal_approx(art.sky.get_shader_parameter("peak"),sin(deg_to_rad(2.7))))
	lab._adjust(0.,"Mainland visibility")
	assert(art.sky.get_shader_parameter("visibility")==0.)
	lab._adjust(0.,"Mainland bearing")
	lab._adjust(60.,"Mainland span")
	assert(art.sky.get_shader_parameter("east_axis").is_equal_approx(Vector2.UP))
	assert(is_equal_approx(art.sky.get_shader_parameter("span"),deg_to_rad(60)))
	lab.choose(5)
	assert(art.values==Styles.defaults(5) and art.sky.get_shader_parameter("visibility")>0.)
	lab._lighting(true)
	assert(art.env.sky==initial and not art.sky.get_shader_parameter("salish"))
	lab._lighting(false)
	assert(art.env.sky==art.sky_resource and art.sky.get_shader_parameter("salish"))
	walker.set_physics_process(false)
	for i in 108:
		lab.choose((i+1)%6)
		if graphics:
			await get_tree().process_frame
		assert(cam.global_transform==pose and walker.position==p and cam.fov==72.)
		assert(terrain.volume.material==(baseline if not art.style else art.ground))
		assert(terrain.counts()[0]==meshes)
	assert(geographic==world.plan.heights.to_byte_array())
	assert(terrain.queries.point(cut)==after and terrain.queries.point(cut,true)==original)
	assert(terrain.queries.point(cut-Vector3.UP*2.)==layer)
	assert(art.env.sky==initial and meta==var_to_bytes(world.metadata()))
	assert(terrain.freshwater.bits==bits and surface==terrain.freshwater.sample(Vector2(world.plan.views.Pond.x,world.plan.views.Pond.z)))
	assert(FileAccess.get_sha256(manifest)==digest and terrain.checkpoint.read_manifest())
	lab.choose(4)
	lab._adjust(1.45,"Contrast")
	lab._lighting(true)
	assert(art.env.sky==initial and art.values.Contrast==1.45)
	lab.choose(4)
	assert(art.values==Styles.defaults())
	if graphics:
		lab.choose(5)
		lab.toggle_panel()
		await snap("../salish/panel-"+DisplayServer.get_name())
		lab.choose(4)
		lab.toggle_panel()
	lab.navigate(1)
	await settle()
	lab.walk()
	await settle()
	assert(walker.position.distance_to(p)<.1)
	assert(game.production(world,true))
	terrain = game.lab
	await settle()
	game.developer.open_art()
	assert(game.developer.art_lab.art.style==4)
	assert(terrain.queries.point(cut)==after and terrain.queries.point(cut-Vector3.UP*2.)==layer)
	assert(FileAccess.get_sha256(manifest)==digest)
	# A deliberately isolated ocean request must ask for an alternative.
	terrain.relocate(Vector3(1984,1,1984))
	var deadline := Time.get_ticks_msec()+20000
	while not terrain.recovery_needed and Time.get_ticks_msec()<deadline:
		await get_tree().process_frame
	assert(terrain.recovery_needed and game.panel.visible and not walker.is_physics_processing())
	game._retry_shore(world.site)
	await settle()
	assert(walker.position.distance_to(world.plan.sites[world.site])<25. and walker.is_on_floor())
	print("ART CHECK PASS")


func _horizon() -> void:
	var plan: RefCounted = terrain.config.plan
	var beach := -1
	var bluff := -1
	var best := -INF
	for i in plan.heights.size():
		if plan.land[i]!=1:
			continue
		var point: Vector2 = plan.point(i)
		if plan.heights[i]<1.8 and plan.grade[i]<.4 and (beach<0 or point.x>plan.point(beach).x):
			beach = i
		var score: float = point.x+plan.heights[i]*4.
		if plan.distance[i]<64 and plan.heights[i]>15 and score>best:
			bluff = i
			best = score
	assert(beach>=0 and bluff>=0)
	var sites := {"Beach":plan.point(beach),"Bluff":plan.point(bluff),"Summit":Vector2(plan.info.summit.x,plan.info.summit.z)}
	if plan.key==158:
		for name in ["Valley","Ridge","Meadow"]:
			var site: Vector3 = plan.views[name]
			sites[name] = Vector2(site.x,site.z)
	art.select(5)
	for label: String in sites:
		var point: Vector2 = sites[label]
		var pos := Vector3(point.x,terrain.queries.elevation(point,true)+1.68,point.y)
		views.sites[label] = [pos,pos+Vector3.RIGHT,pos]
		await _at(label)
		var prefix := "../salish/%d-%s-"%[plan.key,label]
		if label in ["Valley","Meadow","Ridge"]:
			cam.rotation = Vector3(-.08,-PI/2,0.)
			await snap(prefix+"90")
			art.values["Mainland visibility"] = 0.
			art.apply()
			await snap(prefix+"off")
			art.select(5)
			continue
		for bearing in range(0,360,45):
			cam.rotation = Vector3(-.08,-deg_to_rad(bearing),0.)
			await snap(prefix+str(bearing))
		cam.rotation = Vector3(-.08,-PI/2,0.)
		for strength: float in [0.,.25,.8,1.]:
			art.values["Mainland visibility"] = strength
			art.values["Mainland contrast"] = 1.65 if strength==1. else 1.
			art.apply()
			await snap(prefix+"east-"+str(strength))
		art.select(5)
		if label=="Beach":
			cam.rotation.y = PI/2
			art.values["Mainland visibility"] = 0.
			art.apply()
			await snap(prefix+"west-off")
			art.select(5)
			cam.rotation.y = -PI/2
			for angle in [55,100]:
				cam.fov = angle
				await snap(prefix+"fov-"+str(angle))
			cam.fov = 72.
			if plan.key==158:
				var base := cam.global_transform
				for j in 90:
					var t := (j+1)/90.
					cam.global_transform = base.translated_local(Vector3(2.*t,.52*sin(PI*t),-t))
					cam.rotate_y(deg_to_rad(-20.*t))
					await get_tree().process_frame
					if (j+1)%15==0:
						await snap(prefix+"walk-"+str(j+1))
				cam.global_transform = base


func _visual_contract() -> void:
	var seed_value := World.new(158).derive("art/mainland")
	var profile := Mainland.profile(seed_value)
	assert(profile.get_data()==Mainland.profile(seed_value).get_data())
	assert(profile.get_data()!=Mainland.profile(World.new(155).derive("art/mainland")).get_data())
	assert(profile.get_data().size()==Mainland.WIDTH*4)
	assert(Plan.point(Plan.index(Vector2.ZERO)+1)==Vector2.RIGHT*8)
	assert(Plan.point(Plan.index(Vector2.ZERO)-512)==Vector2.UP*8)
	assert(preload("../production/materials.gd").NAMES==["Air","Grass-covered soil","Topsoil","Subsoil","Clay","Sand","Gravel","Weathered rock","Solid rock","Bedrock"])
	var slab := VoxelBuffer.new()
	slab.create(Enclosure.EDGE,1,Enclosure.EDGE)
	slab.fill_f(-1.,VoxelBuffer.CHANNEL_SDF)
	slab.set_voxel_f(1.,24,0,24,VoxelBuffer.CHANNEL_SDF)
	assert(Enclosure.closed(slab))
	for x in 24:
		slab.set_voxel_f(1.,x,0,24,VoxelBuffer.CHANNEL_SDF)
	assert(not Enclosure.closed(slab))
	print("VISUAL CONTRACT PASS")


func _ridge_cost() -> void:
	art.select(5)
	await _at("Shore")
	cam.rotation = Vector3(-.08,-PI/2,0.)
	var base := cam.global_transform
	var samples := [[],[]]
	for state: int in [0,1,1,0,1,0,0,1]:
		art.values["Mainland visibility"] = state*.8
		art.apply()
		for j in 60:
			await get_tree().process_frame
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		for j in 600:
			var angle := TAU*j/600.
			cam.global_transform = base.translated_local(Vector3(.5*sin(angle),.03*cos(4.*angle),0.))
			cam.rotate_y(.28*sin(angle))
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now-last)*.001)
			last = now
		samples[state].append_array(times)
		print("RIDGE ",state," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
		report_phase("PASS "+str(state),times,roundi(times.reduce(func(s: float,v: float) -> float: return s+v,0.)*1000.))
	for state in 2:
		var times: Array[float] = []
		times.assign(samples[state])
		report_phase("MAINLAND "+str(state),times,roundi(times.reduce(func(s: float,v: float) -> float: return s+v,0.)*1000.))


func _west() -> void:
	var plan: RefCounted = terrain.config.plan
	var shore := -1
	for i in plan.heights.size():
		if plan.land[i]==1 and plan.heights[i]<2. and (shore<0 or plan.point(i).x<plan.point(shore).x):
			shore = i
	assert(shore>=0)
	var point: Vector2 = plan.point(shore)
	var pos := Vector3(point.x,terrain.queries.elevation(point,true)+1.68,point.y)
	views.sites["West"] = [pos,pos+Vector3.LEFT,pos]
	await _at("West")
	cam.rotation = Vector3(-.08,PI/2,0.)
	for state in ["off","default","rotated"]:
		art.select(5)
		if state=="off":
			art.values["Mainland visibility"] = 0.
		if state=="rotated":
			art.values["Mainland bearing"] = 270.
		art.apply()
		await snap("../salish/%d-West-%s"%[plan.key,state])
	if plan.key==158:
		await _at("Shore")
		for state in ["off","default"]:
			art.select(5)
			if state=="off":
				art.values["Mainland visibility"] = 0.
			art.apply()
			await snap("../salish/158-Bay-"+state)


# Compare the large developer jump with and without an eviction after a dig.
# Each trial enters a fresh, disposable island. Hold the same start in both.
func _seasonal(edited: bool) -> void:
	art.select(Styles.SALISH)
	terrain.relocate(Vector3(-697.83,25,-1215.78))
	await settle()
	if edited:
		var cut := walker.position+Vector3.RIGHT*5.
		cut.y = terrain.queries.elevation(Vector2(cut.x,cut.z))-.35
		assert(terrain.editor.apply("dig",cut,1.5))
		await settle()
	terrain.relocate(Vector3(-566.87,49,-1272.17))
	await settle()
	var blocks: Array = terrain.counts()
	var frames_ms: Array[float] = []
	var peak := 0.
	var stats := {}
	var start := Time.get_ticks_usec()
	var previous := start
	terrain.relocate(terrain.config.plan.views.Seasonal)
	while game.loading:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var ms := (now-previous)*.001
		frames_ms.append(ms)
		if ms>peak:
			peak = ms
			stats = VoxelEngine.get_stats().tasks
		previous = now
	assert(not terrain.recovery_needed)
	print("SEASONAL edited ",edited," source ",blocks," at peak ",stats)
	report_phase("JUMP "+str(edited),frames_ms,previous-start)


func _ground_plate(key: int, native: bool) -> void:
	var labels: Array = SERIES.get(key,["Shore","Beach"]).duplicate()
	labels.append_array({
		158:["Turf","Near","Sand","Gravel","Bank","CreekCut","SandCut","Samples"],
		155:["Turf","PondEdge"],845305:["RockEdge"],845306:["Wet","Bank"],
		845310:["DryFoot"],845530:["Sand","Gravel"],845571:["PondEdge"],
		845643:["Turf"],157:["Sand","Gravel"],160:["Sand","Gravel"]
	}[key])
	if "Excavation" in labels:
		labels.erase("Excavation")
		labels.append("Excavation")
	if native:
		labels = ["Turf","Excavation"] if key==158 else ["Sand","Gravel"]
	if terrain.rocks:
		labels = {845305:["Cliff","Rock","RockEdge","Ridge"],845310:["Cliff"],845306:["Beach","Cliff"],
			845643:["Summit"],845571:["PondEdge"],158:["Summit","Excavation"]}[key]
	var prefix := ("../rocks/" if terrain.rocks else ("../details/" if details else "../ground/"))+("native" if native else "full")+"-"+str(key)+"-"
	for label: String in labels:
		var restrict := OS.get_environment("ART_VIEWS")
		if restrict and not label in restrict.split(","):
			continue
		if label=="Samples":
			var bench := preload("../art/ground/bench.gd").new()
			terrain.add_child(bench)
			for i in range(1,7):
				bench.build(i,cam,art)
				if details:
					bench.populate(1)
					cam.position = bench.position+Vector3(0,1.72,2.38)
					cam.look_at(bench.position+Vector3(0,0,.95))
				await _pair(prefix+bench.Surfaces.MODES[i],bench)
			if details:
				for family in bench.Catalog.NAMES.size():
					bench.build(3 if family<=11 else 6,cam,art)
					bench.populate(1,family)
					cam.position = bench.position+Vector3(0,.52,1.47)
					cam.look_at(bench.position+Vector3(0,.04,.83))
					await snap("../details/object-%02d"%family)
			bench.free()
			continue
		var source: String = {"Turf":"Meadow","Near":"Meadow","DryFoot":"Dry","RockEdge":"Rock",
			"Wet":"Wetland","Bank":"Creek","CreekCut":"Creek","PondEdge":"Pond"}.get(label,"")
		if source or label in ["Sand","Gravel","SandCut"]:
			var site: Vector3 = views.sites[source][2] if source else _shore_point(label=="Gravel")
			if label=="PondEdge" or label=="Bank" or label=="CreekCut":
				site = _water_edge(site)
			var eye := views._eye(terrain,site)
			if label=="Near":
				eye.y -= 1.17
			views.sites[label] = [eye,eye+Vector3(.24,-1.,-.52),eye]
			if label.ends_with("Cut"):
				var bottom := eye-Vector3.UP*1.94
				views.sites[label] = [eye+Vector3(0,1,2.5),bottom,bottom]
			var xz := Vector2(eye.x,eye.z)
			print("PROBE ",key," ",label," ",terrain.queries.surface(xz,true)," ",terrain.config.plan.query(xz))
		await _at(label)
		if label=="Excavation":
			for depth: float in [.75,3.1,5.]:
				assert(terrain.editor.apply("dig",views.excavation-Vector3.UP*depth,3.))
				await settle()
			await _at(label)
		elif label.ends_with("Cut"):
			assert(terrain.editor.apply("dig",views.sites[label][2],2.))
			await settle()
			await _at(label)
		await _pair(prefix+label)
		if terrain.rocks and label in ["Rock","Cliff","Summit","PondEdge"]:
			await _rock_close(key,label)
		elif not terrain.rocks and details and label in ["Sand","Gravel","Bank","RockEdge","Wet","PondEdge","Turf","DryFoot","Summit"]:
			await _close(prefix,label)


func _close(prefix: String, label: String) -> void:
	var choices: Array = [8,11] if label=="Sand" else [1,2,4,12,17,5]
	for kind: int in choices:
		var best := INF
		var pos := Vector3.ZERO
		for items: Array in terrain.details.cells.values():
			for item: Dictionary in items:
				if item.id.y==kind:
					var p: Vector3 = item.transform.origin
					var score := p.distance_to(terrain.viewer.position)-p.distance_to(p+item.transform.basis.x)*8.
					if score<best:
						pos = p
						best = score
		if best==INF:
			continue
		var eye := pos+Vector3(.11,.19,.46)
		var floor_hit: Dictionary = terrain.details.support._hit(eye)
		if floor_hit:
			eye.y = floor_hit.position.y+.18
		cam.position = eye
		cam.look_at(pos)
		await _pair(prefix+label+str(kind))
		if label!="Sand":
			break


func _pair(path: String, bench: MeshInstance3D = null) -> void:
	if details:
		art.previous_ground = false
		art.select(5)
		await _wait_details()
		print("DETAIL ",path,terrain.details.metrics())
	var transform := cam.global_transform
	var count: int = terrain.counts()[0]
	# Hold built-in shader TIME across the material swap, including ripples.
	var speed := Engine.time_scale
	Engine.time_scale = 0.
	for i in 2:
		art.previous_ground = i==0 and not details
		if details:
			terrain.details.visible = i==1
		art.select(5)
		if path.ends_with("Overview"):
			art.env.fog_density = .00005
		if bench:
			bench.update_material(art)
			if details:
				bench.objects.visible = i==1
		assert(art.detailed()==(details or i==1))
		await snap(path+"-"+str(i))
		assert(cam.global_transform==transform and terrain.counts()[0]==count)
	Engine.time_scale = speed


func _shore_point(gravel: bool) -> Vector3:
	var plan: RefCounted = terrain.config.plan
	var best := INF
	var found := -1
	for i: int in plan.cells:
		if plan.distance[i]>24 or plan.heights[i]<.7 or plan.heights[i]>2.5:
			continue
		var score := absf(plan.grade[i]-(.49 if gravel else .15))+.095*absf(plan.heights[i]-1.5)
		if score<best:
			best = score
			found = i
	assert(found>=0)
	return views._site(plan,found)


func _water_edge(site: Vector3) -> Vector3:
	var best := INF
	var result := site
	var center := Vector2(site.x,site.z)
	var grid: RefCounted = terrain.freshwater.grid
	for k: int in grid.quads:
		if grid.quads.has(k+2048):
			continue
		var point: Vector2 = grid.position(k)+Vector2(1,2.5)
		if point.distance_squared_to(center)<best:
			best = point.distance_squared_to(center)
			result = Vector3(point.x,0,point.y)
	return result

func _wait_details(limit := 2400) -> void:
	for i in limit:
		await get_tree().process_frame
		if terrain.rocks and (terrain.rocks.todo or terrain.rocks.quiet):
			continue
		if not terrain.details.enabled or (terrain.details.center!=Vector2i.MAX and terrain.details.todo.is_empty() and terrain.details.pending.is_empty()):
			return
	assert(false,"Decoration queues failed to drain")


# Keep the extreme all-in-frustum cost probe separate from field density.
func _capacity() -> void:
	terrain.details.configure(1,false)
	var bench := preload("../art/ground/bench.gd").new()
	terrain.add_child(bench)
	bench.build(4,cam,art)
	var pool := preload("../art/details/batches.gd").new()
	bench.add_child(pool)
	cam.position = bench.position+Vector3(0,2.9,1.5)
	cam.rotation = Vector3(-PI*.5,0.,0.)
	var rng := RandomNumberGenerator.new()
	rng.seed = 155
	for count: int in [0,2500,5000,10000,20000]:
		var prep := Time.get_ticks_usec()
		for i in range(pool.active,count):
			var slot := (i*7919)%20000
			var p := Vector3((slot%200-99.5)*.028,0.,.25+floorf(slot/200.)*.025)
			assert(cam.is_position_in_frustum(p+bench.position))
			var basis := Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*.03)
			pool.insert({"key":i%3,"transform":Transform3D(basis,p),"color":Color("898178"),"reach":12.})
		var cost := Time.get_ticks_usec()-prep
		for i in 50:
			await get_tree().process_frame
		var times: Array[float] = []
		var start := Time.get_ticks_usec()
		var last := start
		for frame_index in 240:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now-last)*.001)
			last = now
		print("CAPACITY ",pool.active," slots ",pool.capacity," prep_us ",cost," draws ",
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," RSS/HWM ",memory())
		report_phase("FIXTURE "+str(count),times,last-start)
	bench.free()


func _diagnose(label: String, trial: int) -> void:
	var center: Vector3 = views.sites[label][2]
	var errors := PackedFloat32Array()
	var space: PhysicsDirectSpaceState3D = terrain.get_world_3d().direct_space_state
	for i in range(-16,17):
		var p := center+Vector3.RIGHT*i*.5
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*24.,p-Vector3.UP*24.,1))
		if hit:
			errors.append(absf(hit.position.y-terrain.queries.elevation(Vector2(p.x,p.z),true)))
	errors.sort()
	print("CONTACT ",trial," ",errors.size()," ",errors[errors.size()>>1]," ",errors[-1])
	if not graphics:
		return
	var path := "../rocks/%s-%d-"%[label,trial]
	await snap(path+"default")
	art.select(5,{"Faceting":0.,"Surface relief":0.})
	await snap(path+"smooth")
	var light: DirectionalLight3D = terrain.sun
	light.visible = false
	await snap(path+"ambient")
	light.visible = true
	art.select(5)
	terrain.viewer.position += Vector3.RIGHT*112.
	for i in 90:
		await get_tree().physics_frame
	while terrain.counts()[2]:
		await get_tree().physics_frame
	await snap(path+"coarse")


func _rock_close(key: int,label: String) -> void:
	var best := {}
	var target: Vector3 = terrain.viewer.position
	for items: Dictionary in terrain.rocks.cells.values():
		for item: Dictionary in items.values():
			if item.pose.origin.distance_to(target)>13.:
				continue
			if not best or item.length>best.length:
				best = item
	if not best:
		return
	var p: Vector3 = best.pose.origin
	print("SPECIMEN ",key," ",label," ",best.id," ",best.key," ",p," ",best.length," talus ",best.talus)
	var dir := Vector3(best.pose.basis.y.x,0,best.pose.basis.y.z).normalized()
	if dir.length()<.5:
		dir = Vector3.BACK
	for j in 2:
		cam.position = p+dir*(best.length*(1.16+j)+.55)+Vector3.UP*(.49*best.length+.55+j)
		cam.look_at(p+Vector3.UP*best.length*.19)
		await snap("../rocks/field-%d-%s-%d"%[key,label,j])
