extends Node

const Walker = preload("walker.gd")
const Coast = preload("../coast/coast.gd")
const ArtStyles = preload("../art/styles.gd")
const STYLE_KEY := "Island style"
const CONFIG := "user://settings.cfg"
const SCALES := [0.5, 0.67, 0.8, 1.0]
@onready var walker: Walker = $Walker
@onready var coast: Coast = $Coast
var panel := PanelContainer.new()
var pages := VBoxContainer.new()
var stats := Label.new()
var support_overlay: Control
var playing := false
var editing := false
var options := ConfigFile.new()
var next_update := 0
var automated := false
var developer: Node
var pending_style := -1
var browser: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	walker.process_mode = Node.PROCESS_MODE_PAUSABLE
	var args := OS.get_cmdline_user_args()
	automated = "--island" in args or "--production" in args or "--verify" in args or "--lab-test" in args or "--lab" in args or "--benchmark" in args or "--smoke" in args
	walker.spawn = Vector3(coast.SPAWN.x, coast.height(coast.SPAWN.x,coast.SPAWN.y)+0.08, coast.SPAWN.y)
	walker.reset()
	_build_ui()
	add_child(controls)
	if not automated and FileAccess.file_exists(CONFIG):
		options.load(CONFIG)
	apply()
	menu()
	if "--island" in args:
		if args.size()>1 and args[1]=="contact":
			_start_tool("res://tests/world/travel.gd" if OS.get_environment("TRAVEL")=="1" else "res://tests/world/contact.gd")
		elif args.size()>1 and args[1]=="render":
			_start_tool("res://tests/world/render.gd")
		elif args.size()>1 and args[1]=="world":
			_start_tool("res://tests/world/run.gd")
		elif "art" in args and args[2]=="legacy":
			_start_tool("res://tests/art_legacy.gd")
		elif "art" in args and args[2]=="rock_expedition":
			_start_tool("res://tests/rock_expedition.gd")
		elif "art" in args and args[2]=="rock_walk":
			_start_tool("res://tests/rock_walk.gd")
		elif "art" in args and args[2] in ["rock_write","rock_read"]:
			_start_tool("res://tests/rock_test.gd")
		elif "art" in args and args[2] in ["ground_write","ground_read"]:
			_start_tool("res://tests/ground_test.gd")
		elif "art" in args:
			_start_tool("res://tests/art_route.gd" if args[2].is_valid_int() or args[2]=="sample" else "res://tests/art_study.gd")
		else:
			_start_tool("res://tests/island_route.gd")
	if "--production" in args:
		_start_tool("res://tests/production_route.gd")
	if "--verify" in args:
		_start_tool("res://tests/production_test.gd")
	if "--lab-test" in args:
		_start_tool("res://tests/lab_smoke.gd")
	if "--lab" in args:
		_start_tool("res://tests/lab_route.gd")
	if "--benchmark" in args:
		_start_tool("res://tests/route.gd")
	elif "--smoke" in args:
		_start_tool("res://tests/smoke.gd")
	elif "--settings-test" in args:
		_start_tool("res://tests/settings.gd")


func _start_tool(path: String) -> void:
	var tool: Node = load(path).new()
	add_child(tool)


# Zero follows the preset, so existing settings need no migration.
func visual_level(key: String, fallback := -1) -> int:
	var level := int(options.get_value("game",key,0))-1
	return level if level in [0,1,2] else fallback


func apply() -> void:
	walker.sensitivity = options.get_value("game","Sensitivity",0.12)
	walker.eyes.fov = options.get_value("game","Field of view",72)
	get_viewport().scaling_3d_scale = SCALES[options.get_value("game","Render scale",3)]
	if lab:
		lab.quality(options.get_value("game","Quality",1))
	if developer and developer.presentation:
		developer.presentation.graphics_quality = options.get_value("game","Quality",1)
		developer.presentation.material_level = visual_level("Salish material")
		developer.presentation.apply()
		if lab.rocks:
			lab.rocks.quality = developer.presentation.graphics_quality
			lab.rocks.last = Vector3.INF
		lab.details.configure(visual_level("Island decoration",developer.presentation.graphics_quality),options.get_value("game","Ground details",true))
		if developer.art_lab:
			developer.art_lab.refresh_details()
	coast.quality(options.get_value("game","Quality",1))
	if automated:
		return
	var fullscreen: bool = options.get_value("game","Fullscreen",false)
	var sync: bool = options.get_value("game","VSync",true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if sync else DisplayServer.VSYNC_DISABLED)


func _box(color: Color, pad: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(12)
	style.set_content_margin_all(pad)
	return style


func _build_ui() -> void:
	$UI.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	panel.offset_left = 68
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.add_theme_stylebox_override("panel",_box(Color("102f32ed"),32))
	pages.custom_minimum_size.x = 352
	pages.add_theme_constant_override("separation",10)
	panel.add_child(pages)
	$UI.add_child(stats)
	stats.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	stats.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	stats.offset_right = -16
	stats.offset_top = 16
	stats.add_theme_stylebox_override("normal",_box(Color("10232be8"),12))
	stats.add_theme_font_size_override("font_size",18)
	stats.hide()


func _label(title: String, size: int, color := Color("fff5d9")) -> Label:
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	pages.add_child(label)
	return label


func _button(title: String, action: Callable, primary := false) -> void:
	var button := Button.new()
	button.text = title
	button.add_theme_font_size_override("font_size",21)
	button.add_theme_stylebox_override("normal",_box(Color("ffcf83") if primary else Color("285050"),11))
	button.add_theme_stylebox_override("hover",_box(Color("41807a"),11))
	button.add_theme_color_override("font_color",Color("193034") if primary else Color.WHITE)
	button.pressed.connect(action)
	pages.add_child(button)


func _clear() -> void:
	pages.add_theme_constant_override("separation",10)
	for child in pages.get_children():
		pages.remove_child(child)
		child.queue_free()
	panel.reset_size()


func menu() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	editing = false
	panel.show()
	controls.refresh()
	_clear()
	_label("S A L I S H    S E A      /      01",16,Color("f9c580"))
	_label("Paused" if playing else "Island",68)
	var island: bool = developer!=null and lab.config.plan!=null
	var subtitle: String = lab.config.title if island else (STYLES[lab.mode] if lab else "Cedar Cove     •     San Juan Islands")
	if not playing and "--art-lab" in OS.get_cmdline_user_args():
		subtitle = "Art Style Lab    ·    Generate or load an island"
	_label(subtitle,18,Color("bddbd0"))
	_button("Resume" if playing else "Explore",play,true)
	if not island:
		if not playing and ClassDB.class_exists("VoxelLodTerrain"):
			_button("Generate New Island",browse.bind(false))
			_button("Saved Islands",browse.bind(true))
		_button("Terrain Lab",controls.menu)
		if ClassDB.class_exists("VoxelLodTerrain"):
			_button("Production Terrain Test",production_menu)
	_button("Settings",settings)
	if playing:
		_button("Main menu",confirm_exit if island else home)
	else:
		_button("Quit",get_tree().quit)
	_label("WASD   Walk      Shift   Sprint      Space   Jump",15,Color("bddbd0"))


func browse(saved: bool) -> void:
	browser = preload("islands.gd").new()
	browser.open(self,saved)


func offer_shore() -> void:
	menu()
	_clear()
	_label("Choose another landing",26)
	_label(lab.message,16)
	_button("Retry nearby",_retry_shore.bind(-1),true)
	var shore_count: int = lab.config.plan.sites.size()
	var next_site := shore_count # Summit if there is no other landing.
	var nearest := INF
	for i in shore_count:
		var distance: float = lab.locations[i].distance_to(lab.target)
		if distance>24. and distance<nearest:
			next_site = i
			nearest = distance
	var site: Vector3 = lab.locations[next_site]
	var alternative := "the summit" if next_site==shore_count else "shore %d"%(next_site+1)
	_button("Try %s  ·  %.0f m away"%[alternative,site.distance_to(lab.target)],_retry_shore.bind(next_site))
	_button("Discard session and leave",home)


func _retry_shore(site: int) -> void:
	if site>=0:
		lab.location = site
	lab.relocate(lab.target if site<0 else lab.locations[site])
	play()


func confirm_exit(reload_save := false) -> void:
	menu()
	_clear()
	_label("Leave this island?",28)
	_label("Unsaved progress will be lost.
Resume and press F5 to save.",17)
	_button("Resume",play,true)
	if reload_save:
		_button("Discard and reload",_reload)
	else:
		_button("Discard and leave",home)


func _reload() -> void:
	play()
	production(lab.config,true)


func home() -> void:
	if lab:
		launch(0,0,0,false)
	playing = false
	walker.reset()
	menu()


func play() -> void:
	panel.hide()
	controls.refresh()
	playing = true
	get_tree().paused = false
	if DisplayServer.get_name() != "headless" and "--island" not in OS.get_cmdline_user_args():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func settings() -> void:
	editing = true
	_clear()
	if get_viewport().size.y<840:
		pages.add_theme_constant_override("separation",1)
	_label("Settings",36)
	_slider("Sensitivity",0.02,0.4,0.01,0.12)
	_slider("Field of view",55,100,1,72)
	pending_style = -1
	_choice(STYLE_KEY,ArtStyles.NAMES,ArtStyles.SALISH)
	_choice("Quality",["Low","Medium","High"],1)
	for key: String in ["Salish material","Island decoration"]:
		_choice(key,["Preset","Low","Medium","High"],0)
	_choice("Render scale",["50%","67%","80%","100%"],3)
	for key: String in ["Fullscreen","VSync","Ground details"]:
		var toggle := CheckButton.new()
		toggle.text = key
		toggle.add_theme_font_size_override("font_size",20)
		toggle.button_pressed = options.get_value("game",key,key!="Fullscreen")
		toggle.toggled.connect(func(value: bool) -> void: options.set_value("game",key,value))
		pages.add_child(toggle)
	_button("Apply and return",save_settings,true)


func save_settings() -> void:
	apply()
	if pending_style>=0 and developer and developer.presentation:
		if developer.art_lab:
			developer.art_lab.choose(pending_style)
		else:
			developer.presentation.select(pending_style)
	pending_style = -1
	if not automated and options.save(CONFIG) != OK:
		push_warning("Could not write settings")
	menu()


func _slider(key: String, low: float, high: float, step: float, initial: float) -> void:
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.value = options.get_value("game",key,initial)
	var label := _label(key+"     "+str(slider.value),19)
	slider.value_changed.connect(func(value: float) -> void:
		options.set_value("game",key,value)
		label.text = key+"     "+str(value))
	pages.add_child(slider)


func _choice(key: String, items: Array, initial: int) -> void:
	var choice := OptionButton.new()
	for item: String in items:
		choice.add_item(key+"     "+item)
	choice.selected = options.get_value("game",key,initial)
	if key==STYLE_KEY:
		choice.item_selected.connect(func(index: int) -> void: pending_style = index)
	choice.add_theme_font_size_override("font_size",20)
	choice.item_selected.connect(func(value: int) -> void: options.set_value("game",key,value))
	pages.add_child(choice)


func _input(event: InputEvent) -> void:
	if is_instance_valid(browser):
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
			browser.close()
			get_viewport().set_input_as_handled()
		return
	if developer and (lab.saving or lab.recovery_needed):
		return
	if developer:
		if developer.art_input(event):
			return
		developer.handle(event)
	else:
		controls.handle(event)
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F3:
		if event.shift_pressed and developer and lab:
			stats.show()
			if support_overlay:
				_close_support()
			else:
				support_overlay = load("res://game/support_overlay.gd").new()
				$UI.add_child(support_overlay)
		else:
			stats.visible = not stats.visible
			_close_support()
	elif event.keycode == KEY_ESCAPE:
		if editing:
			save_settings()
		elif not panel.visible:
			menu()
		elif playing:
			play()
		get_viewport().set_input_as_handled()


func resolution() -> Vector2i:
	return Vector2i(Vector2(get_viewport().size)*get_viewport().scaling_3d_scale)


func _process(delta: float) -> void:
	if lab and not controls.restoring and not get_tree().paused:
		if walker.is_physics_processing() or loading:
			lab.viewer.position = walker.position
		if loading and (lab.ready_to_walk() if developer else floor_hit()):
			loading = false
			walker.set_physics_process(true)
			controls.refresh()
	if not stats.visible or Time.get_ticks_msec() < next_update:
		return
	next_update = Time.get_ticks_msec()+250
	var memory := Performance.get_monitor(Performance.MEMORY_STATIC)
	stats.text = "%d FPS    %.2f ms\n%d draws    %d primitives\n%s    %s    %s" % [
		Engine.get_frames_per_second(),delta*1000,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"%.1f MiB static" % (memory/1048576) if memory>0 else "Memory n/a",
		RenderingServer.get_current_rendering_method(),resolution()]
	if lab:
		stats.text += "\n"+STYLES[lab.mode]+lab.metrics()
		if support_overlay:
			support_overlay.refresh(lab,options.get_value("game","Quality",1))


const STYLES = preload("lab_controls.gd").STYLES
var lab: Node
var controls := preload("lab_controls.gd").new()
var loading := false


func floor_hit() -> bool:
	var p := walker.position
	return not walker.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP,p+Vector3.DOWN*60,1,[walker.get_rid()])).is_empty()


func launch(style: int, key: int, distance: int, trees: bool) -> void:
	_leave_production()
	if lab:
		lab.free()
		lab = null
	if style:
		if coast.is_inside_tree():
			remove_child(coast)
		lab = load("res://lab/terrain.gd").new()
		lab.setup(style,key,distance,trees)
		add_child(lab)
		lab.quality(options.get_value("game","Quality",1))
		walker.spawn = lab.spawn
	else:
		if not coast.is_inside_tree():
			add_child(coast)
		walker.spawn = Vector3(0,coast.height(0,15)+0.08,15)
	walker.set_collision_mask_value(2,style!=0)
	walker.recovery_y = -28.0 if style else -0.85
	loading = style!=0
	walker.set_physics_process(not loading)
	walker.reset()
	controls.clear()
	play()


func _exit_tree() -> void:
	if is_instance_valid(coast) and not coast.is_inside_tree():
		coast.free()

func production_menu() -> void:
	_clear()
	_label("Production Terrain Test",28)
	var world: RefCounted = load("res://production/world.gd").new(controls.key)
	var seed_input := SpinBox.new()
	seed_input.prefix = "Seed"
	seed_input.min_value = -2147483648
	seed_input.max_value = 2147483647
	seed_input.value = world.key
	seed_input.update_on_text_changed = true
	seed_input.value_changed.connect(func(value: float) -> void: world.key = int(value))
	pages.add_child(seed_input)
	var smooth := CheckButton.new()
	smooth.text = "Smooth terrain    ·    256 m"
	smooth.toggled.connect(func(on: bool) -> void: world.facets = 0.0 if on else .28)
	pages.add_child(smooth)
	_button("Start fresh",production.bind(world,false))
	_button("Restore checkpoint",production.bind(world,true))
	_label("Save with F5 before leaving. Unsaved edits are lost.",14)
	_button("Back",menu)


func _close_support() -> void:
	if support_overlay:
		support_overlay.queue_free()
		support_overlay = null


func _leave_production() -> void:
	_close_support()
	if developer:
		remove_child(developer)
		developer.queue_free()
		developer = null
		walker.set_collision_mask_value(3,false)
		walker.terrain = null
		walker.eyes.make_current()
		walker.eyes.far = 700
		walker.floor_max_angle = PI/4
		walker.eyes.position.y = 1.65


func production(world: RefCounted, restore := false) -> bool:
	var checkpoint: RefCounted = load("res://production/checkpoint.gd").new()
	if not checkpoint.open(world,world.identifier(),restore):
		var reason: String = checkpoint.error
		if is_instance_valid(browser):
			browser.status.text = reason
		elif developer and not panel.visible:
			lab.message = reason
		else:
			_label(reason,15)
		return false
	var previous: int = developer.presentation.style if restore and developer and developer.art_lab else -1
	var next: Node = load("res://production/test.tscn").instantiate()
	next.initialize(world,walker,checkpoint)
	_leave_production()
	if lab:
		lab.free()
	if coast.is_inside_tree():
		remove_child(coast)
	lab = next
	add_child(lab)
	lab.quality(options.get_value("game","Quality",1))
	controls.clear()
	developer = load("res://game/production_controls.gd").new()
	developer.terrain = lab
	add_child(developer)
	if world.plan:
		var index: int = options.get_value("game",STYLE_KEY,ArtStyles.SALISH)
		developer.present(index if index>=0 and index<ArtStyles.NAMES.size() else ArtStyles.SALISH)
		lab.details = load("res://art/details/stream.gd").new()
		lab.add_child(lab.details)
		lab.details.setup(lab,visual_level("Island decoration",developer.presentation.graphics_quality),options.get_value("game","Ground details",true))
		if world.plan.version==5:
			lab.rocks = load("res://art/rocks/stream.gd").new()
			lab.add_child(lab.rocks)
			lab.rocks.setup(lab,developer.presentation)
			walker.set_collision_mask_value(3,true)
		if previous>=0 or "--art-lab" in OS.get_cmdline_user_args():
			developer.open_art(previous)
	walker.terrain = lab
	walker.eyes.far = maxf(700,world.distance*1.5)
	walker.floor_max_angle = deg_to_rad(49)
	walker.spawn = lab.spawn
	walker.reset()
	lab.relocate(lab.spawn)
	play()
	return true
