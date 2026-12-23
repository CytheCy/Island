extends Node
## Session-only UI. No Voxel Tools classes here, so Cedar Cove works on a clean checkout.
const STYLES := ["Cedar Cove","Blocky Voxel Terrain","Smooth Voxel Terrain","Hybrid Stylized Voxel Terrain","Production Terrain Test"]
const MATERIALS := ["Grass","Topsoil","Subsoil","Stone","Sand","Gravel"]
const SIZES := [0.75,1.5,3.0]
const DISTANCES := [64,128,256]
const SAVE := "user://terrain-lab-1.bin"
@onready var game := get_parent()
var hud := Label.new()
var aim := Label.new()
var key := 155
var distance := 128
var trees := true
var enabled := false
var size_index := 1
var material := 1
var restoring := false
const VIEWS = preload("../lab/views.gd").VIEWS
var survey: Camera3D
var view_index := -1


func _ready() -> void:
	game.get_node("UI").add_child(hud)
	game.get_node("UI").add_child(aim)
	hud.position = Vector2(16,16)
	hud.add_theme_stylebox_override("normal",game._box(Color("10232be8"),9))
	aim.text = "+"
	aim.add_theme_font_size_override("font_size",24)
	aim.add_theme_constant_override("outline_size",5)
	aim.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	aim.grow_horizontal = Control.GROW_DIRECTION_BOTH
	aim.grow_vertical = Control.GROW_DIRECTION_BOTH
	clear()


func clear() -> void:
	view_index = -1
	survey = null
	game.walker.set_process_unhandled_input(true)
	enabled = false
	restoring = false
	hud.hide()
	aim.hide()


func menu() -> void:
	game._clear()
	game._label("Terrain Lab",36)
	game._button(STYLES[0],game.launch.bind(0,key,distance,trees))
	if ClassDB.class_exists("VoxelLodTerrain"):
		var seed_input := SpinBox.new()
		seed_input.prefix = "Seed"
		seed_input.min_value = -2147483648
		seed_input.max_value = 2147483647
		seed_input.value = key
		seed_input.update_on_text_changed = true
		seed_input.value_changed.connect(func(value: float) -> void: key = int(value))
		game.pages.add_child(seed_input)
		var view := OptionButton.new()
		for meters: int in DISTANCES:
			view.add_item("View distance     %d m" % meters)
		view.selected = DISTANCES.find(distance)
		view.item_selected.connect(func(index: int) -> void: distance = DISTANCES[index])
		game.pages.add_child(view)
		var toggle := CheckButton.new()
		toggle.text = "Cedar grove"
		toggle.button_pressed = trees
		toggle.toggled.connect(func(value: bool) -> void: trees = value)
		game.pages.add_child(toggle)
		for i in range(1,4):
			game._button(STYLES[i],start.bind(i))
		game._label("New runs clear edits. F5 saves a lab snapshot.",15)
		if FileAccess.file_exists(SAVE):
			game._button("Load snapshot",restore)
	else:
		game._label("Run ./install-lab.sh and restart for voxels.",16)
	game._button("Back",game.menu)


func start(style: int) -> void:
	game.launch(style,key,distance,trees)


func refresh() -> void:
	aim.visible = enabled and not game.panel.visible
	hud.visible = game.lab!=null and not game.panel.visible
	if not hud.visible:
		return
	hud.text = STYLES[game.lab.mode]+"    ·    F4  Edit    F6  Views"
	if game.loading:
		hud.text = "Restoring snapshot…" if restoring else "Loading terrain…"
	elif survey:
		hud.text += "\n%s    F6  Next    F7  Walk" % VIEWS.keys()[view_index]
	elif enabled:
		hud.text += "\nLMB  Dig    RMB  Add    Wheel  %.2f m    1–6  %s\nR  Reset    F5  Snapshot    F9  Load" % [SIZES[size_index],MATERIALS[material-1]]


func handle(event: InputEvent) -> void:
	if game.loading or game.panel.visible or not game.lab:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if survey and event.keycode in [KEY_F6,KEY_F7] and game.lab.counts()[2]>0:
			hud.text = "Streaming view…    Try again when ready"
			return
		if survey and event.keycode not in [KEY_F6,KEY_F7]:
			return
		match event.keycode:
			KEY_F6: next_view()
			KEY_F7:
				if survey:
					survey.free()
					clear()
					game.walker.eyes.make_current()
					game.loading = true
			KEY_F4: enabled = not enabled
			KEY_F5:
				save()
				return
			KEY_F9:
				restore()
				return
			KEY_R:
				if enabled:
					game.menu()
					game._clear()
					game._label("Reset this landscape?",26)
					var lab: Node = game.lab
					game._button("Discard current edits",game.launch.bind(lab.mode,lab.world_seed,lab.radius,lab.decorations))
					game._button("Cancel",game.play)
			_:
				if enabled and event.keycode>=KEY_1 and event.keycode<=KEY_6:
					material = event.keycode-KEY_1+1
				else:
					return
		refresh()
	elif enabled and event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: size_index = mini(size_index+1,SIZES.size()-1)
			MOUSE_BUTTON_WHEEL_DOWN: size_index = maxi(size_index-1,0)
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
				sculpt(event.button_index==MOUSE_BUTTON_RIGHT)
				return
		refresh()


func sculpt(add: bool) -> void:
	var cam: Camera3D = game.walker.eyes
	var p := cam.global_position
	var ray := PhysicsRayQueryParameters3D.create(p,p-cam.global_basis.z*12,1,[game.walker.get_rid()])
	var hit := cam.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return
	var r: float = SIZES[size_index]
	var center: Vector3 = hit.position+hit.normal*(0.3 if add else -0.3)*r
	if add and center.distance_to(game.walker.position+Vector3.UP)<r+1:
		return
	var start_time := Time.get_ticks_usec()
	if game.lab.edit(center,r,add,material):
		game.lab.watch_collision(ray,hit.position,start_time)


func save() -> void:
	var lab: Node = game.lab
	var file := FileAccess.open(SAVE,FileAccess.WRITE)
	if not file:
		hud.text = "Could not open lab snapshot"
		return
	file.store_var([lab.mode,lab.world_seed,lab.radius,lab.decorations,lab.history,
		game.walker.position,game.walker.rotation.y,game.walker.eyes.rotation.x])
	file.close()
	refresh()
	hud.text += "    Saved"


func restore() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var file := FileAccess.open(SAVE,FileAccess.READ)
	var record: Variant = file.get_var(false)
	if not record is Array or record.size()!=8 or record[0] not in [1,2,3] or record[2] not in DISTANCES:
		hud.text = "Invalid snapshot"
		return
	game.launch(record[0],record[1],record[2],record[3])
	var lab: Node = game.lab
	restoring = true
	refresh()
	for stroke: Array in record[4]:
		lab.viewer.position = stroke[0]
		# A writable data block may still have its original mesh in flight.
		# Finish that job before submitting the replacement.
		if not await wait_for_stream(lab):
			return
		if not lab.edit(stroke[0],stroke[1],stroke[2],stroke[3]):
			replay_failed()
			return
	game.walker.position = record[5]
	game.walker.rotation.y = record[6]
	game.walker.eyes.rotation.x = record[7]
	lab.viewer.position = record[5]
	if await wait_for_stream(lab):
		restoring = false


func wait_for_stream(lab: Node) -> bool:
	var quiet_frames := 0
	var end := Time.get_ticks_msec()+30000
	while quiet_frames<8:
		await get_tree().physics_frame
		if not is_instance_valid(lab) or game.lab!=lab:
			return false
		if Time.get_ticks_msec()>end:
			replay_failed()
			return false
		if not get_tree().paused and lab.counts()[2]==0:
			quiet_frames += 1
		else:
			quiet_frames = 0
	return true


func replay_failed() -> void:
	restoring = false
	game.menu()
	game._label("Replay incomplete. Retry from Terrain Lab.",15)


func next_view() -> void:
	if not survey:
		survey = Camera3D.new()
		game.lab.add_child(survey)
		survey.fov = game.walker.eyes.fov
		survey.near = game.walker.eyes.near
		survey.far = game.walker.eyes.far
		survey.make_current()
		game.walker.set_physics_process(false)
		game.walker.set_process_unhandled_input(false)
		enabled = false
	view_index = (view_index+1)%VIEWS.size()
	var view: Array = VIEWS.values()[view_index]
	survey.position = view[0]
	survey.look_at(view[1])
	game.lab.viewer.position = survey.position


func _process(_delta: float) -> void:
	if survey and hud.text.begins_with("Streaming") and game.lab.counts()[2]==0:
		refresh()
