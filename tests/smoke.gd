extends Node

const Game = preload("../game/main.gd")
@onready var game: Game = get_parent()
var failed := false


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func capture(title: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	check(image.save_png("res://benchmarks/"+title+".png")==OK,"Screenshot failed")


func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._input(event)


func _ready() -> void:
	await get_tree().process_frame
	check(game.panel.visible and get_tree().paused,"Missing menu")
	await capture("menu")
	game.settings()
	await get_tree().process_frame
	await capture("settings")
	game.options.set_value("game","Field of view",75)
	game.save_settings()
	var player := game.walker
	check(player.eyes.fov == 75,"FOV change failed")
	game.play()
	if DisplayServer.get_name() != "headless":
		check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,"Capture failed")
	await frames(40)
	check(player.is_on_floor(),"Spawn collision failed")
	await capture("shore")
	var start := player.position
	Input.action_press("north")
	await frames(40)
	check(player.position.z < start.z-1,"Walking failed")
	Input.action_press("sprint")
	await frames(16)
	check(player.velocity.z < -5,"Sprint failed")
	Input.action_release("north")
	Input.action_release("sprint")
	await frames(30)
	var ground := player.position.y
	Input.action_press("jump")
	await frames(12)
	Input.action_release("jump")
	check(player.position.y > ground+0.35,"Jump failed")
	await frames(55)
	check(player.is_on_floor(),"Landing failed")
	player.look(Vector2(60,15))
	check(player.rotation.y < 0 and player.eyes.rotation.x < -0.19,"Look failed")
	key(KEY_F3)
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(game.stats.visible and game.panel.visible and get_tree().paused,"Pause or F3 failed")
	check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE,"Release failed")
	await capture("pause")
	key(KEY_ESCAPE)
	check(not get_tree().paused,"Resume failed")
	game.home()
	check(player.position == player.spawn and not game.playing,"Reset failed")
	print("SMOKE FAILED" if failed else "SMOKE PASS")
	get_tree().quit(1 if failed else 0)
