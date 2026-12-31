extends "art_route.gd"
## The two versions share an XZ track and turns. Ray-follow each surface for
## the walking view. The bluff orbit uses identical absolute camera poses.
const Views = preload("../art/views.gd")
var version := 4


func _ready() -> void:
	await get_tree().process_frame
	for revision in [4,5]:
		version = revision
		var plan := Island.new() if version==4 else preload("../island/bedrock.gd").new()
		assert(plan.generate(845305))
		var world := World.new()
		world.use_plan(plan,"Rock walk",plan.access.primary)
		assert(game.production(world))
		terrain = game.lab
		art = game.developer.presentation
		if version==4:
			art.table.set_pixel(40,0,Color(-1.,0.,0.,0.))
			art.apply()
		await settle()
		game.developer.set_process(false)
		game.controls.hud.hide()
		walker.set_physics_process(false)
		cam.top_level = true
		var views := Views.new(terrain)
		views.place("Rock",cam,terrain)
		await _settled()
		var base := cam.transform
		for i in 96:
			var angle := i/95.*PI
			cam.transform = base.translated_local(Vector3(-6.*cos(angle),sin(angle),0.))
			cam.rotate_y(-.42*sin(2.*angle))
			await _frame(i,"turn")
		var rock := Vector3(1516.31,32.39,-1640.54)
		terrain.viewer.position = rock
		await _settled()
		for i in 96:
			var t := float(i)/95.
			var eye := rock+Vector3(-7.+8.*t,0.,3.55)
			var hit: Dictionary = terrain.details.support._hit(eye)
			assert(hit)
			eye.y = hit.position.y+1.65+.026*sin(32.*t)
			cam.position = eye
			cam.look_at(rock+Vector3(.35,0,0))
			terrain.viewer.position = eye
			await _frame(i,"walk")
		cam.top_level = false
		cam.position = Vector3.UP*1.65
		cam.rotation = Vector3.ZERO
		art = null
		game.home()
		for i in 90:
			await get_tree().process_frame
			if i>14 and not VoxelEngine.get_stats().tasks.values().max():
				break
	print("END walk")
	get_tree().quit()


func _settled() -> void:
	for i in 1200:
		await get_tree().process_frame
		if i<100 or terrain.counts()[2] or terrain.details.todo or terrain.details.pending:
			continue
		if not terrain.rocks or not terrain.rocks.todo:
			return
	assert(false)


func _frame(i: int,label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	assert(img.save_jpg("res://benchmarks/rocks/%s-%d-%03d.jpg"%[label,version,i],.96)==OK)
