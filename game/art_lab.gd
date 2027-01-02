extends CanvasLayer
## Created only for a procedural world on developer request.
const Styles = preload("../art/styles.gd")
const Presentation = preload("../art/presentation.gd")
const Views = preload("../art/views.gd")
const Presets = preload("../art/presets.gd")
const LAST := "user://art-style.txt"
const Bench = preload("../art/ground/bench.gd")
const Surfaces = preload("../art/ground/surfaces.gd")
var bench: Bench
var samples := OptionButton.new()
var focus := -1
var earlier := CheckButton.new()
var probe := Label.new()
var game: Node
var terrain: Node
var art: Presentation
var library := Presets.new()
var panel := PanelContainer.new()
var style_picker := OptionButton.new()
var presets := OptionButton.new()
var title := LineEdit.new()
var note := Label.new()
var comparison := CheckButton.new()
var sliders := {}
var labels := {}
var views: Views
var camera: Camera3D
var location := ""
var clean := false
var old_stats := false
var dialog := FileDialog.new()


func setup(owner_game: Node, previous := -1) -> void:
	game = owner_game
	terrain = game.lab
	art = game.developer.presentation
	library.load_library()
	_build()
	var last := art.style
	if previous>=0:
		last = previous
	elif "--art-lab" in OS.get_cmdline_user_args() and FileAccess.file_exists(LAST):
		last = clampi(FileAccess.get_file_as_string(LAST).to_int(),0,Styles.NAMES.size()-1)
	choose(last,{},false)
	panel.hide()


func _build() -> void:
	layer = 3
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_right = -18
	panel.add_theme_stylebox_override("panel",game._box(Color("102f32f5"),18))
	var box := VBoxContainer.new()
	panel.add_child(box)
	box.custom_minimum_size.x = 348
	box.add_theme_constant_override("separation",7)
	var header := _row(box)
	var heading := _label(header,"Art Style Lab",21)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(header,"F8   Return",toggle_panel)
	box.add_child(style_picker)
	for i in Styles.NAMES.size():
		style_picker.add_item("%d   ·   %s"%[i,Styles.NAMES[i]])
	style_picker.item_selected.connect(choose)
	comparison.text = "Materials only   ·   Stage 3D light"
	comparison.toggled.connect(_lighting)
	box.add_child(comparison)
	var section := _row(box)
	_label(section,"Ground Materials",15)
	samples.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for group: String in Surfaces.MODES:
		samples.add_item(group)
	samples.item_selected.connect(inspect_samples)
	section.add_child(samples)
	earlier.text = "4A.1 ground   ·   B"
	earlier.toggled.connect(_baseline)
	var row_ground := _row(box)
	row_ground.add_child(earlier)
	_button(row_ground,"Identify   I",identify)
	add_child(probe)
	probe.position = Vector2(24,96)
	probe.add_theme_stylebox_override("normal",game._box(Color("102f32ee"),14))
	probe.add_theme_color_override("font_color",Color("fff0cf"))
	probe.hide()
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 232
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	_geology(list)
	_details(list)
	var schema := Styles.limits(Styles.SALISH)
	for key: String in schema:
		var row := _row(list)
		_label(row,key,14).custom_minimum_size.x = 144
		var slider := HSlider.new()
		var limits: Array = schema[key]
		slider.min_value = limits[0]
		slider.max_value = limits[1]
		slider.step = limits[2]
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(_adjust.bind(key))
		row.add_child(slider)
		sliders[key] = slider
		labels[key] = _label(row,"",14)
		labels[key].custom_minimum_size.x = 54
	var reset := _row(box)
	_button(reset,"Reset style",func() -> void: choose(art.style))
	_button(reset,"Original Stage 3D",choose.bind(0))
	box.add_child(presets)
	presets.item_selected.connect(_load_item)
	title.placeholder_text = "Name your preset"
	title.max_length = 32
	box.add_child(title)
	var actions := _row(box)
	_button(actions,"Save",_save)
	_button(actions,"Duplicate",_copy.bind(false))
	_button(actions,"Rename",_copy.bind(true))
	var files := _row(box)
	_button(files,"Import JSON",_file.bind(true))
	_button(files,"Export JSON",_file.bind(false))
	box.add_child(note)
	note.add_theme_color_override("font_color",Color("ffcf83"))
	note.add_theme_font_size_override("font_size",14)
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.filters = PackedStringArray(["*.json ; Island visual preset"])
	dialog.file_selected.connect(_selected)
	add_child(dialog)
	_refresh_library("")


func _row(box: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	box.add_child(row)
	return row


func _label(parent: Control, text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color",Color("fce5b5"))
	label.add_theme_font_size_override("font_size",size)
	parent.add_child(label)
	return label


func _button(parent: Control, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_stylebox_override("normal",game._box(Color("285050"),6))
	button.add_theme_stylebox_override("hover",game._box(Color("41807a"),6))
	button.pressed.connect(action)
	parent.add_child(button)


func _adjust(value: float, key: String) -> void:
	art.values[key] = value
	labels[key].text = str(value)
	_apply()


func _apply() -> void:
	art.apply()
	if bench:
		bench.update_material(art)
	_show_samples()
	if location=="Overview":
		art.env.fog_density = .00005


func _lighting(on: bool) -> void:
	art.material_only = on
	comparison.set_pressed_no_signal(on)
	_apply()


func choose(index: int, values := {}, remember := true) -> void:
	values = Styles.defaults(index).merged(values,true)
	art.previous_ground = false
	earlier.set_pressed_no_signal(false)
	earlier.disabled = index!=5
	samples.disabled = index!=5 and not bench
	art.style = index
	art.values = values.duplicate()
	_apply()
	style_picker.select(index)
	for key: String in sliders:
		sliders[key].get_parent().visible = values.has(key)
		if not values.has(key):
			continue
		sliders[key].editable = index!=0
		sliders[key].set_value_no_signal(values[key])
		labels[key].text = str(values[key]) if index else "—"
	presets.select(0)
	title.clear()
	note.text = "Select a treatment to tune" if not index else "Ctrl 0–5   Style     M   Light     H   Hide"
	if not remember:
		return
	var file := FileAccess.open(LAST,FileAccess.WRITE)
	if file:
		file.store_string(str(index))


func _data() -> Dictionary:
	return {"format":1,"name":title.text.strip_edges(),"style":art.style,"values":art.values}


func _refresh_library(selected: String) -> void:
	presets.clear()
	presets.add_item("Saved presets")
	presets.fit_to_longest_item = false
	for key: String in library.items:
		presets.add_item(key)
		if key==selected:
			presets.select(presets.item_count-1)


func _load_item(index: int) -> void:
	if not index:
		return
	var data: Dictionary = library.items[presets.get_item_text(index)]
	choose(int(data.style),data.values)
	title.text = data.name
	presets.select(index)


func _save() -> void:
	var data := _data()
	var replace: String = presets.text if presets.selected>0 and presets.text==data.name else ""
	if library.store(data,replace):
		_refresh_library(data.name)
		note.text = "Saved locally"
	else:
		note.text = library.error


func _copy(rename: bool) -> void:
	if presets.selected<=0:
		note.text = "Choose a saved preset first"
		return
	if library.copy(presets.text,title.text.strip_edges(),rename):
		_refresh_library(title.text.strip_edges())
		_load_item(presets.selected)
		note.text = "Renamed" if rename else "Duplicated"
	else:
		note.text = library.error


func _file(importing: bool) -> void:
	if not importing and not Presets.valid(_data()):
		note.text = "Choose a style and enter a valid name"
		return
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE if importing else FileDialog.FILE_MODE_SAVE_FILE
	dialog.current_file = "" if importing else title.text.strip_edges()+".json"
	dialog.popup_centered_ratio(.75)


func _selected(path: String) -> void:
	if dialog.file_mode==FileDialog.FILE_MODE_SAVE_FILE:
		note.text = "Exported" if library.export_file(path,_data()) else library.error
		return
	var data: Variant = Presets.read_json(path,Presets.MAX_BYTES)
	if not Presets.valid(data):
		note.text = "Invalid visual preset"
		return
	choose(int(data.style),data.values)
	title.text = data.name
	note.text = "Imported · Save to keep a copy"


func toggle_panel() -> void:
	if clean:
		_hide_interface()
	panel.visible = not panel.visible
	get_tree().paused = panel.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if panel.visible else Input.MOUSE_MODE_CAPTURED


func _hide_interface() -> void:
	clean = not clean
	if clean:
		old_stats = game.stats.visible
	probe.visible = not clean and not probe.text.is_empty()
	game.stats.visible = old_stats and not clean


func status() -> String:
	var label: String = Styles.NAMES[art.style]
	if art.style==5:
		label += " 4B" if art.detailed() else " 4A.1"
	label += "   ·   Materials only" if art.material_only else "   ·   Full light"
	if location:
		label += "   /   "+location+"    R   Walk"
	return label+"     Ctrl 0–5   Style     M   Light     [ ]   Views     H   Hide     F8   Tune"


func handle(event: InputEvent) -> bool:
	if dialog.visible:
		return true
	if not event is InputEventKey or not event.pressed or event.echo:
		return panel.visible or camera!=null
	if event.keycode==KEY_F8 or (panel.visible and event.keycode==KEY_ESCAPE):
		toggle_panel()
	elif panel.visible:
		return true
	elif event.ctrl_pressed and event.keycode>=KEY_0 and event.keycode<=KEY_5:
		choose(event.keycode-KEY_0)
	elif event.keycode==KEY_G:
		_toggle_details(not terrain.details.enabled)
	elif event.keycode==KEY_B and art.style==5:
		_baseline(not art.previous_ground)
	elif bench and event.keycode>=KEY_1 and event.keycode<=KEY_4:
		_focus_sample(event.keycode-KEY_1)
	elif event.keycode==KEY_I:
		identify()
	elif event.keycode==KEY_M:
		_lighting(not art.material_only)
	elif event.keycode==KEY_H:
		_hide_interface()
	elif event.keycode in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:
		navigate(1 if event.keycode==KEY_BRACKETRIGHT else -1)
	elif camera and event.keycode in [KEY_R,KEY_ESCAPE]:
		walk()
	elif clean and event.keycode==KEY_ESCAPE:
		_hide_interface()
		return false
	else:
		return camera!=null or (clean and event.keycode==KEY_F3)
	get_viewport().set_input_as_handled()
	return true


func _ensure_camera() -> void:
	if not camera:
		game.walker.set_physics_process(false)
		game.walker.set_process_unhandled_input(false)
		camera = Camera3D.new()
		terrain.add_child(camera)
		camera.fov = 72.
		camera.make_current()


func navigate(step: int) -> void:
	if rock_study:
		_rock_view(1+posmod(rock_picker.selected-1+step,RockGallery.Forms.NAMES.size()))
		return
	if bench and gallery.selected>0:
		_gallery(1+posmod(gallery.selected-1+step,Catalog.NAMES.size()))
		return
	if bench:
		inspect_samples(1+posmod(bench.mode-1+step,6))
		return
	_ensure_camera()
	if not views:
		views = Views.new(terrain)
	var names := views.sites.keys()
	var index := names.find(location) if location else (-1 if step>0 else 0)
	location = names[posmod(index+step,names.size())]
	views.place(location,camera,terrain)
	_apply()


func walk() -> void:
	_close_rocks()
	if bench:
		gallery.select(0)
		bench.free()
		bench = null
		samples.select(0)
		samples.disabled = art.style!=5
	camera.free()
	camera = null
	location = ""
	_apply()
	terrain.viewer.view_distance = terrain.config.distance
	terrain.volume.view_distance = terrain.config.distance*2
	terrain.waves.set_shader_parameter("horizon",1370.)
	game.walker.eyes.make_current()
	terrain.pending_pose = [game.walker.position,game.walker.rotation,game.walker.eyes.rotation]
	terrain.relocate(game.walker.position)


func _baseline(on: bool) -> void:
	art.previous_ground = on
	earlier.set_pressed_no_signal(on)
	_apply()


func inspect_samples(index: int) -> void:
	if index:
		_close_rocks()
	if game.developer.overhead:
		note.text = "Exit overhead with F7 first"
		samples.select(0)
		return
	if not index:
		if bench:
			if panel.visible:
				toggle_panel()
			walk()
		return
	_ensure_camera()
	if not bench:
		bench = Bench.new()
		terrain.add_child(bench)
	focus = -1
	samples.select(index)
	location = Surfaces.MODES[index]
	gallery.select(0)
	bench.build(index,camera,art)
	bench.populate(int(terrain.details.settings.Geometry))
	bench.objects.visible = terrain.details.enabled
	_apply()


func _show_samples() -> void:
	probe.text = ""
	if bench:
		var parts := PackedStringArray()
		for i in 4:
			parts.append("%d  %s"%[Surfaces.IDS[bench.mode][i],Surfaces.NAMES[bench.mode][i]])
		probe.text = "    /    ".join(parts)
		if focus>=0:
			var quality: String = ["Low","Medium","High"][art.quality()] if art.detailed() else "Reference"
			probe.text = "%s   ·   %s   ·   fixed mesh"%[parts[focus],quality]
		probe.text += "\n1–4   Detail     I   All     [ ]   Next set     R   Walk"
	probe.visible = not clean and bench!=null


func _focus_sample(index: int) -> void:
	focus = index
	var x := -3.+2.*index
	camera.position = bench.position+Vector3(x,1.24,1.67)
	camera.look_at(bench.position+Vector3(x,0.,.78))
	_show_samples()


func identify() -> void:
	if bench:
		inspect_samples(bench.mode)
		return
	if probe.visible and not panel.visible:
		probe.hide()
		probe.text = ""
		return
	probe.visible = true
	probe.text = "Point the center at nearby ground within 16 m"
	var eye: Camera3D = get_viewport().get_camera_3d()
	var origin := eye.global_position
	var ray := PhysicsRayQueryParameters3D.create(origin,origin-eye.global_basis.z*16.,1,[game.walker.get_rid()])
	var hit := eye.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or not art.surfaces.complete:
		return
	var pos: Vector3 = hit.position
	var p := Vector2(pos.x,pos.z)
	var plan: RefCounted = terrain.config.plan
	var data: Dictionary = plan.query(p)
	var sample: Dictionary
	for step: float in [.08,.32,.66]:
		sample = terrain.queries.point((pos-hit.normal*step).snapped(Vector3.ONE*.5))
		if sample.get("solid",false):
			break
	if data.is_empty() or not sample.get("solid",false):
		return
	var env := Surfaces.sample(art.surfaces.region,p)
	var fresh: bool = terrain.freshwater!=null and terrain.freshwater.sample(p).body_id!=0
	var label := Surfaces.classify(sample.material,hit.normal.y,pos.y,env,data.cliff,data.get("wetland",0.),fresh)
	var quality: String = ["Low","Medium","High"][art.quality()] if art.detailed() else Styles.NAMES[art.style]+" reference"
	probe.text = "%d  %s   /   %s%s\nMoisture %.2f   ·   %s   ·   grade %.2f   ·   hardness %.2f\nLOD 0 collision   ·   %s    /    I   Clear"%[
		sample.material,terrain.Materials.NAMES[sample.material],label,"  ·  freshwater" if fresh else "",
		env.r,data.get("geology","Coast"),data.cliff,env.b,quality]


const Catalog = preload("../art/details/catalog.gd")
var detail_toggle := CheckButton.new()
var gallery := OptionButton.new()
var overrides := {}
var detail_fields := {}


func _details(list: Control) -> void:
	var row := _row(list)
	detail_toggle.text = "Ground Details   G"
	detail_toggle.button_pressed = terrain.details.enabled
	detail_toggle.toggled.connect(_toggle_details)
	row.add_child(detail_toggle)
	var grid := CheckBox.new()
	grid.text = "Cells"
	grid.toggled.connect(_tune.bind("Cells"))
	detail_fields.Cells = grid
	row.add_child(grid)
	gallery.add_item("Object gallery")
	for family: String in Catalog.NAMES:
		gallery.add_item(family)
	gallery.item_selected.connect(_gallery)
	list.add_child(gallery)
	for key: String in ["Density","Stone","Gravel","Shell","Organic","Moss","Distance","Geometry","Shadows","Seed"]:
		var line := _row(list)
		_label(line,key,14).custom_minimum_size.x = 155
		var control := SpinBox.new()
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.step = 1. if key in ["Distance","Seed","Geometry","Shadows"] else .01
		control.max_value = {"Distance":24,"Seed":2147483647,"Geometry":2,"Shadows":2}.get(key,4.)
		control.min_value = 4 if key=="Distance" else 0
		control.value = terrain.details.settings[key]
		detail_fields[key] = control
		control.value_changed.connect(_tune.bind(key))
		line.add_child(control)
	_label(list,"Ground Materials",16)


func refresh_details() -> void:
	overrides.clear()
	detail_toggle.set_pressed_no_signal(terrain.details.enabled)
	for key: String in detail_fields:
		if key=="Cells":
			detail_fields[key].set_pressed_no_signal(false)
		else:
			detail_fields[key].set_value_no_signal(terrain.details.settings[key])


func _tune(value: Variant, key: String) -> void:
	overrides[key] = value
	_toggle_details(detail_toggle.button_pressed)


func _toggle_details(on: bool) -> void:
	detail_toggle.set_pressed_no_signal(on)
	terrain.details.configure(terrain.details.quality,on,overrides)
	if bench:
		bench.populate(int(terrain.details.settings.Geometry),gallery.selected-1)
		bench.objects.visible = on


func _gallery(index: int) -> void:
	if not index:
		inspect_samples(0)
		return
	var family := index-1
	inspect_samples(3 if family<=Catalog.DRIFT else 6)
	if not bench:
		return
	gallery.select(index)
	bench.populate(int(terrain.details.settings.Geometry),family)
	bench.objects.visible = terrain.details.enabled
	location = Catalog.NAMES[family]
	camera.position = bench.position+Vector3(0,.52,1.47)
	camera.look_at(bench.position+Vector3(0,.04,.83))
	probe.text = location+"    /    3 enlarged variations     [ ]   Next family     G   Compare     R   Walk"


const RockGallery = preload("../art/rocks/gallery.gd")
var rock_picker := OptionButton.new()
var rock_study: RockGallery
var rock_controls := {"Variant":-1,"Geometry":2,"Shadows":1,"Palette":-1,"Range":36,
	"Density":1.,"Weathering":1.,"Minerals":1.,"Moss and lichen":1.,"Fractures":1.,
	"Geological shading":true,"Independent rocks":true}


func _geology(list: Control) -> void:
	_label(list,"Geology",17)
	rock_picker.add_item("Rock gallery")
	for family in RockGallery.Forms.NAMES:
		rock_picker.add_item(family)
	rock_picker.item_selected.connect(_rock_view)
	list.add_child(rock_picker)
	for key: String in ["Geological shading","Independent rocks","Collision","Supports","LOD"]:
		if key!="Geological shading" and not terrain.rocks:
			continue
		var check := CheckBox.new()
		check.text = key
		check.button_pressed = rock_controls.get(key,false)
		check.toggled.connect(_rock_control.bind(key))
		list.add_child(check)
	for key: String in ["Variant","Palette","Geometry","Shadows","Weathering","Minerals","Moss and lichen","Fractures","Range","Density"]:
		var line := _row(list)
		_label(line,{"Palette":"Palette (-1 Auto)","Variant":"Variant (-1 All)","Range":"Distance (m)"}.get(key,key),14).custom_minimum_size.x = 155
		var field := SpinBox.new()
		field.min_value = {"Palette":-1,"Variant":-1,"Range":20}.get(key,0)
		field.max_value = {"Palette":7,"Variant":9,"Range":36,"Density":1}.get(key,2)
		field.step = 1. if key in ["Palette","Variant","Geometry","Shadows","Range"] else .05
		field.value = rock_controls[key]
		field.value_changed.connect(_rock_control.bind(key))
		line.add_child(field)


func _rock_control(value: Variant,key: String) -> void:
	if key in ["Variant","Palette","Geometry","Shadows","Range"]:
		value = int(value)
	rock_controls[key] = value
	var c := rock_controls
	art.table.set_pixel(40,0,Color(c.Weathering if c["Geological shading"] else -1.,c.Minerals,c["Moss and lichen"],c.Fractures))
	art.live.update(art.table)
	if terrain.rocks:
		terrain.rocks.visible = c["Independent rocks"]
		if terrain.rocks.settings.has(key):
			terrain.rocks.tune(value,key)
	if rock_study:
		_rock_view(rock_picker.selected)


func _close_rocks() -> void:
	if rock_study:
		rock_study.free()
		rock_study = null
		rock_picker.select(0)


func _rock_view(index: int) -> void:
	if not index:
		if rock_study:
			walk()
		return
	_ensure_camera()
	if bench:
		bench.free()
		bench = null
		samples.select(0)
		gallery.select(0)
	if not rock_study:
		rock_study = RockGallery.new()
		terrain.add_child(rock_study)
	rock_picker.select(index)
	location = RockGallery.Forms.NAMES[index-1]
	rock_study.display(camera,art,index-1,rock_controls)
