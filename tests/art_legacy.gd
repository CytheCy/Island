extends "island_route.gd"
const Views = preload("../art/views.gd")


func _ready() -> void:
	await get_tree().process_frame
	for constructor: GDScript in [Plan,preload("../island/geology.gd"),Hydro,Island]:
		var plan: Plan = constructor.new()
		assert(plan.generate(155))
		var world := World.new()
		world.use_plan(plan,"Legacy")
		var before := var_to_bytes(world.metadata())
		game.options.set_value("game",game.STYLE_KEY,plan.version-1)
		assert(game.production(world))
		assert(game.developer.presentation.style==plan.version-1)
		terrain = game.lab
		await settle()
		assert(await terrain.save())
		game.options.erase_section_key("game",game.STYLE_KEY)
		assert(game.production(world,true))
		assert(game.developer.presentation.style==5)
		terrain = game.lab
		await settle()
		var original: ShaderMaterial = game.developer.presentation.baseline
		var file: String = terrain.checkpoint.directory+"manifest"
		var digest := FileAccess.get_sha256(file)
		var key := InputEventKey.new()
		key.pressed = true
		key.keycode = KEY_F8
		game._input(key)
		var lab: CanvasLayer = game.developer.art_lab
		assert(lab.panel.visible)
		game._input(key)
		assert(not lab.panel.visible)
		key.ctrl_pressed = true
		for style in [1,2,3,4,5,0]:
			key.keycode = KEY_0+style
			game._input(key)
			assert(lab.art.style==style)
			await get_tree().process_frame
		assert(terrain.volume.material==original)
		assert(Views.new(terrain).sites.has("Summit"))
		assert(FileAccess.get_sha256(file)==digest and var_to_bytes(world.metadata())==before)
		print("ART RESTORE ",plan.version," PASS")
		game.home()
		for i in 20:
			await get_tree().process_frame
	print("END legacy art")
	get_tree().quit()
