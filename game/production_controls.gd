extends Node

const Terrain = preload("../production/terrain.gd")
const SIZES := [.75,1.5,3.]
var terrain: Terrain
var enabled := false
var size_index := 1
var material := 1
var operation := 0
var overhead: Camera3D
@onready var game := get_parent()
@onready var hud: Label = game.controls.hud


func _process(_delta: float) -> void:
	if game.panel.visible:
		return
	hud.visible = true
	game.controls.aim.visible = enabled and not overhead and not game.loading
	if game.loading or terrain.saving:
		hud.text = "Saving…" if terrain.saving else "Waiting for terrain…"
		return
	hud.text = "Production Terrain Test    F4  Edit    F6  Travel    F7  Overhead    F5  Save    F9  Load"
	if enabled:
		hud.text += "\nLeft  %s (Tab)    Right  Add    Wheel  %.2f m    1–9  %s    Z/Y  Undo/redo" % [
			terrain.editor.OPS[operation],SIZES[size_index],terrain.Materials.NAMES[material]]
	hud.text += "\n"+terrain.message


func handle(event: InputEvent) -> void:
	if game.loading or terrain.saving or game.panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F7:
			if overhead:
				overhead.free()
				game.walker.eyes.make_current()
				game.walker.set_physics_process(true)
				game.walker.set_process_unhandled_input(true)
			else:
				overhead = Camera3D.new()
				terrain.add_child(overhead)
				overhead.position = game.walker.position+Vector3.UP*80
				overhead.rotation.x = -PI*.5
				overhead.make_current()
				game.walker.set_physics_process(false)
				game.walker.set_process_unhandled_input(false)
			return
		if overhead:
			return
		match event.keycode:
			KEY_F6:
				terrain.location = (terrain.location+1)%terrain.LOCATIONS.size()
				terrain.relocate(terrain.LOCATIONS[terrain.location])
			KEY_HOME: terrain.relocate(terrain.LOCATIONS[0])
			KEY_F5: terrain.save()
			KEY_F9: game.production(terrain.config,true)
			KEY_F4: enabled = not enabled
			KEY_TAB:
				if enabled:
					operation = (operation+1)%terrain.editor.OPS.size()
			KEY_Z,KEY_Y:
				if enabled and not terrain.editor.history(event.keycode==KEY_Y):
					terrain.message = "History unavailable here"
			_:
				if enabled and event.keycode>=KEY_1 and event.keycode<=KEY_9:
					material = event.keycode-KEY_1+1
	elif enabled and not overhead and event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: size_index = mini(2,size_index+1)
			MOUSE_BUTTON_WHEEL_DOWN: size_index = maxi(0,size_index-1)
			MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT:
				sculpt("add" if event.button_index==MOUSE_BUTTON_RIGHT else terrain.editor.OPS[operation])


func sculpt(op: String) -> void:
	var cam: Camera3D = game.walker.eyes
	var p := cam.global_position
	var ray := PhysicsRayQueryParameters3D.create(p,p-cam.global_basis.z*12,1,[game.walker.get_rid()])
	var hit := cam.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return
	var radius: float = SIZES[size_index]
	var center: Vector3 = hit.position
	if op in ["dig","add"]:
		center += hit.normal*radius*(.3 if op=="add" else -.3)
	var start := Time.get_ticks_msec()
	if terrain.editor.apply(op,center,radius,material):
		terrain.message = ""
		terrain.probe = ray
		terrain.previous_hit = hit.position
		terrain.stroke_time = start
		terrain.collision_ms = -1
	else:
		terrain.message = "Move away from the brush or wait for streaming"
