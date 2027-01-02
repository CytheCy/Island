extends Node

const Game = preload("../game/main.gd")
@onready var game: Game = get_parent()


func _ready() -> void:
	if OS.get_environment("ISLAND_TEST_HOME") != OS.get_environment("XDG_DATA_HOME") or OS.get_environment("ISLAND_TEST_HOME").is_empty():
		get_tree().quit(2)
		return
	if "--write" in OS.get_cmdline_user_args():
		game.settings()
		for child in game.pages.get_children():
			if child is HSlider:
				child.value = child.max_value
			if child is OptionButton:
				child.item_selected.emit(3 if child.get_item_text(0).begins_with("Salish material") else 0)
			if child is CheckButton:
				child.button_pressed = not child.button_pressed
		game.save_settings()
		print("SETTINGS WRITE")
	else:
		if not (game.walker.eyes.fov == 100 and is_equal_approx(game.walker.sensitivity,0.4)
			and game.visual_level("Salish material")==2 and not game.coast.sun.shadow_enabled and game.get_viewport().scaling_3d_scale == 0.5
			and game.options.get_value("game","Fullscreen",false)
			and game.options.get_value("game",game.STYLE_KEY,-1)==0
			and not game.options.get_value("game","Ground details",true)
			and not game.options.get_value("game","VSync",true)):
			push_error("Settings did not survive restart")
			get_tree().quit(1)
			return
		print("SETTINGS PASS")
	get_tree().quit()
