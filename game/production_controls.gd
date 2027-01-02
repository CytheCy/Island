extends Node

const Terrain = preload("../production/terrain.gd")
const SIZES := [.75,1.5,3.]
var terrain: Terrain
var enabled := false
const Presentation = preload("../art/presentation.gd")
var presentation: Presentation
var enclosure: RefCounted
var art_lab: CanvasLayer
var size_index := 1
var material := 1
var operation := 0
var overhead: Camera3D
@onready var game := get_parent()
@onready var hud: Label = game.controls.hud


func _physics_process(_delta: float) -> void:
	if enclosure and presentation.style==Presentation.Styles.SALISH:
		enclosure.update(terrain)


func _process(_delta: float) -> void:
	if game.panel.visible:
		return
	if art_lab and (art_lab.clean or art_lab.panel.visible):
		hud.hide()
		game.controls.aim.hide()
		return
	hud.visible = true
	game.controls.aim.visible = enabled and not overhead and not game.loading and not (art_lab and art_lab.camera)
	if game.loading or terrain.saving:
		hud.text = "Saving…" if terrain.saving else "Waiting for terrain…"
		return
	hud.text = (terrain.config.title if terrain.config.plan else "Production Terrain Test")+"    F4  Edit    F6  Travel    F7  Overhead    F5  Save    F9  Load"
	if terrain.config.plan:
		hud.text = art_lab.status() if art_lab else hud.text+"    F8  Art Style Lab"
	if enabled and not (art_lab and art_lab.camera):
		hud.text += "\nLeft  %s (Tab)    Right  Add    Wheel  %.2f m    1–9  %s    Z/Y  Undo/redo" % [
			terrain.editor.OPS[operation],SIZES[size_index],terrain.Materials.NAMES[material]]
	hud.text += "\n"+terrain.message


func present(index: int) -> void:
	var start := Time.get_ticks_usec()
	presentation = Presentation.new(terrain)
	presentation.graphics_quality = game.options.get_value("game","Quality",1)
	presentation.material_level = game.visual_level("Salish material")
	presentation.select(index)
	enclosure = preload("../art/enclosure.gd").new()
	terrain.editor.changed.connect(enclosure.invalidate)
	terrain.preparation.presentation = Time.get_ticks_usec()-start


func open_art(previous := -1) -> void:
	if not art_lab:
		art_lab = load("res://game/art_lab.gd").new()
		add_child(art_lab)
		art_lab.setup(game,previous)


func art_input(event: InputEvent) -> bool:
	if not terrain.config.plan or game.loading or terrain.saving or game.panel.visible:
		return false
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode==KEY_F8 or (event.ctrl_pressed and event.keycode>=KEY_0 and event.keycode<=KEY_5)):
		open_art()
	if art_lab and overhead and event is InputEventKey and event.keycode in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:
		return true
	return art_lab!=null and art_lab.handle(event)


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
				terrain.location = (terrain.location+1)%terrain.locations.size()
				terrain.relocate(terrain.locations[terrain.location])
			KEY_HOME: terrain.relocate(terrain.locations[0])
			KEY_F5: terrain.save()
			KEY_F9:
				if terrain.config.plan:
					game.confirm_exit(true)
				else:
					game.production(terrain.config,true)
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
