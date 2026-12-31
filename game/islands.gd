extends CenterContainer
## One cancellable worker, one queued replacement, bounded history.
const Plan = preload("../island/plan.gd")
const Geo = preload("../island/geology.gd")
const Hydro = preload("../island/hydrology.gd")
const Island = preload("../island/character.gd")
const Recipes = preload("../island/recipes.gd")
var locks: Array[CheckBox] = []
var advanced := TabContainer.new()
var gallery := VBoxContainer.new()
var builder: HBoxContainer
var submitted := {}
var domains: Array[LineEdit] = []
const World = preload("../production/world.gd")
const Checkpoint = preload("../production/checkpoint.gd")
var game: Node
var chart := preload("chart.gd").new()
var seed_input := LineEdit.new()
var title := LineEdit.new()
var summary := Label.new()
var hint: Label
var status := Label.new()
var mode := OptionButton.new()
var sliders: Array[HSlider] = []
var history: Array[Dictionary] = []
var cursor := -1
var previous: Button
var next: Button
var explore: Button
var worker := Thread.new()
var active: Plan
var queued: Dictionary
var restoring: Dictionary
var requested_values: Array


func open(owner_game: Node, saved: bool) -> void:
	game = owner_game
	game.panel.hide()
	game.get_node("UI").add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",game._box(Color("102f32fa"),24))
	add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	card.add_child(row)
	if saved:
		_catalog(row)
	else:
		builder = row
		card.add_child(gallery)
		gallery.hide()
		_builder(row)


func _label(box: Control, text: String, size := 16) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color("ffe4aa"))
	box.add_child(label)
	return label


func _button(box: Control, text: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_stylebox_override("normal",game._box(Color("ffcf83") if primary else Color("285050"),9))
	button.add_theme_stylebox_override("hover",game._box(Color("428882"),9))
	button.add_theme_color_override("font_color",Color("102f32") if primary else Color.WHITE)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	box.add_child(button)
	return button


func _builder(row: HBoxContainer) -> void:
	var left := VBoxContainer.new()
	row.add_child(left)
	chart.custom_minimum_size = Vector2(512,512)
	chart.clip_contents = true
	left.add_child(chart)
	hint = _label(left,"Click a start   ·   Wheel to zoom   ·   Right drag to pan",15)
	var side := VBoxContainer.new()
	row.add_child(side)
	side.custom_minimum_size.x = 318
	side.add_theme_constant_override("separation",6)
	_label(side,"New island",32)
	title.placeholder_text = "Island name"
	title.max_length = 32
	side.add_child(title)
	side.add_child(summary)
	_label(side,"WORLD SEED",13)
	seed_input.max_length = 11
	seed_input.placeholder_text = "Signed integer"
	seed_input.text_submitted.connect(func(_s: String) -> void: request())
	side.add_child(seed_input)
	var buttons := HBoxContainer.new()
	side.add_child(buttons)
	_button(buttons,"Generate",request)
	_button(buttons,"Random island",randomize_seed).tooltip_text = "Start fresh and reset locks. Use Locks to randomize only unlocked inputs."
	var nav := HBoxContainer.new()
	side.add_child(nav)
	previous = _button(nav,"‹  Previous",move.bind(-1))
	next = _button(nav,"Next  ›",move.bind(1))
	for label: String in ["Coastal chart","Coast distance","Exposure","Components","Regions","10 m contours","Watersheds","Direction · hue","Flow area","Soil moisture","Wetlands","Flood risk","Sediment","Erosion",
			"Regional hardness","Elevation","Slope","Freshwater","Rock exposure","Agriculture","Settlement","Access","Harbors","3D relief"]:
		mode.add_item(label)
	mode.item_selected.connect(func(i: int) -> void:
		hint.text = {21:"Lime road   ·   Teal walk   ·   Amber hike   ·   Violet crossing",
			22:"Green ring   ·   Connected waterfront terraces",
			23:"Drag to orbit   ·   Wheel to zoom   ·   Double-click to reset"}.get(i,"Click a start   ·   Wheel to zoom   ·   Right drag to pan")
		if chart.plan:
			chart.display(chart.plan,chart.site,i))
	side.add_child(mode)
	var library := HBoxContainer.new()
	side.add_child(library)
	_button(library,"Compare",compare)
	_button(library,"Recipes",recipes)
	_button(library,"Save recipe",favorite)
	advanced.custom_minimum_size = Vector2(348,540)
	row.add_child(advanced)
	advanced.hide()
	_button(side,"Advanced tendencies",func() -> void: advanced.visible = not advanced.visible)
	_build_controls()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.y = 52
	side.add_child(status)
	explore = _button(side,"Start exploration",start,true)
	explore.tooltip_text = "The gold start is provisional. If the ground fails the live safety check you may land at another shore."
	_button(side,"Main menu",close)
	randomize_seed()


func _build_controls() -> void:
	sliders.resize(Island.LABELS.size())
	locks.resize(4+sliders.size())
	for j in 4:
		var tab := ScrollContainer.new()
		tab.name = ["Coast","Rock","Water","Locks"][j]
		tab.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		advanced.add_child(tab)
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_child(column)
		var field := LineEdit.new()
		field.placeholder_text = "Use world seed"
		field.max_length = 11
		domains.append(field)
		var label: String = ["Coast","Geology","Water","Character"][j]
		locks[j] = _lock(column,"Lock "+label.to_lower()+" inputs")
		column.add_child(field)
		var reroll := _button(column,"New "+label.to_lower(),shuffle.bind(j))
		locks[j].toggled.connect(func(locked: bool) -> void: reroll.disabled = locked)
		if j==3:
			_label(column,"Character sets shared Auto biases.\nLocks preserve inputs. Downstream\nterrain and water are recalculated.",15)
			_button(column,"Randomize unlocked",shuffle.bind(-1))
			_button(column,"Reset all locks",unlock)
			_button(column,"Reset to defaults",reset)
			continue
		_label(column,"Check to lock   ·   Generate to apply",14)
		var sections: Dictionary = [{"Shape":[0,22,23,24],"Coastline":[1,2,3,5,4,6],"Development":[30]},
			{"Geology":[7,8,9,25,11,10,14,15,33],"Countryside":[13,12,26,27],"Development":[31,32]},
			{"Freshwater":[16,17,28,29,19,18],"Weathering":[20,21]}][j]
		for section: String in sections:
			_label(column,section.to_upper(),13)
			for i: int in sections[section]:
				_parameter(column,i)


func _lock(box: Control, text: String) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	box.add_child(check)
	return check


func _parameter(column: Control, i: int) -> void:
	var caption := _lock(column,Island.LABELS[i]+"   Auto")
	locks[4+i] = caption
	var slider := HSlider.new()
	slider.min_value = -1
	slider.max_value = 100
	slider.step = 0.
	slider.value = -1
	slider.tooltip_text = {22:"Spine direction, west through east and back",9:"Move the mountain toward the sea",
		15:"Shorten the rise behind rocky shores",27:"Deeper soil on sheltered ground",
		29:"Explore adjoining hollows where runoff permits",30:"Favor protected, gentler shores",
		31:"Gentler lowland benches",32:"More open country between hills",33:"Contrast soft and resistant regions"}.get(i,"Move right for more. Left edge restores Auto.")
	slider.value_changed.connect(func(v: float) -> void:
		caption.text = Island.LABELS[i]+"   "+("Auto" if v<0 else ("%.0f°"%(v*3.6-180.) if i==22 else "%.0f%%"%v)))
	column.add_child(slider)
	sliders[i] = slider


func unlock() -> void:
	for check in locks:
		check.button_pressed = false


func reset() -> void:
	unlock()
	for field in domains:
		field.clear()
	for slider in sliders:
		slider.value = -1


func randomize_seed() -> void:
	reset()
	seed_input.text = str(randi_range(0,2147483647))
	request()


func shuffle(which: int) -> void:
	if cursor<0 or active or queued:
		return
	var current: Island = chart.plan
	var keys := [current.coast_seed,current.geo_seed,current.hydro_seed,current.character_seed]
	if which>=0 and locks[which].button_pressed:
		return
	for j in 4:
		var change := (which<0 or which==j) and not locks[j].button_pressed
		domains[j].text = str(randi_range(0,2147483647) if change else keys[j])
		if j==3:
			continue
		for i: int in Island.GROUPS[j]:
			if locks[j].button_pressed or locks[4+i].button_pressed:
				if sliders[i].value<0:
					sliders[i].value = current.settings[i]*100.
			elif change:
				sliders[i].value = -1
	if which<0:
		seed_input.text = str(randi_range(0,2147483647))
	request()


func request() -> void:
	if not seed_input.text.is_valid_int() or int(seed_input.text)<-2147483648 or int(seed_input.text)>2147483647:
		status.text = "Enter a signed 32-bit integer."
		return
	for field in domains:
		if field.text and (not field.text.is_valid_int() or int(field.text)<-2147483648 or int(field.text)>2147483647):
			status.text = "Invalid domain seed."
			return
	var values := []
	for j in sliders.size():
		var percent := sliders[j].value
		# Preserve resolved inputs exactly when a reroll freezes an Auto slider.
		# Converting through a displayed percentage can lose the last bit.
		if chart.plan and percent==chart.plan.settings[j]*100.:
			values.append(chart.plan.settings[j])
		else:
			values.append(-1. if percent<0 else percent/100.)
	_queue(int(seed_input.text),values)
	_refresh()


func _queue(key: int, values: Array, record := {}, recipe := {}, importing := false) -> void:
	if active:
		active.cancelled = true
	queued = {"key":key,"settings":values,"record":record}
	if not record:
		queued.recipe = recipe
		queued.importing = importing
		queued.character_seed = int(domains[3].text) if domains[3].text else key
		queued.coast_seed = int(domains[0].text) if domains[0].text else key
		queued.hydro_seed = int(domains[2].text) if domains[2].text else key
		queued.geo_seed = int(domains[1].text) if domains[1].text else key
	status.text = "Updating preview…  Previous chart retained." if cursor>=0 else "Preparing island…"


func _process(_delta: float) -> void:
	if worker.is_alive():
		return
	if worker.is_started():
		var success: bool = worker.wait_to_finish()
		var result := active
		active = null
		if not result.cancelled:
			if not success:
				status.text = result.error
				if not restoring:
					_refresh()
			elif restoring:
				var data: Array = restoring.data
				if data[11]<0 or data[11]>=result.sites.size():
					status.text = "Invalid saved landing"
					return
				var world := World.new()
				world.use_plan(result,data[8],data[11],restoring.id)
				_launch(world,true)
				return
			else:
				if submitted.recipe and (submitted.recipe.site>=result.sites.size() or submitted.recipe.chart!=result.chart.get_data().hex_encode().sha256_text()):
					status.text = "Recipe differs from regenerated chart."
					_refresh()
					return
				var recipe: Dictionary = submitted.recipe
				var first: int = result.access.primary
				var name_text := title.text if title.text and (cursor<0 or title.text!="Salish %d"%history[cursor].plan.key) else "Salish %d"%result.key
				if recipe:
					if submitted.importing and not Recipes.save(recipe):
						status.text = "Could not save imported recipe."
						_refresh()
						return
					first = recipe.site
					name_text = recipe.name
					for j in locks.size():
						locks[j].button_pressed = recipe.locks[j]
				_remember()
				history.resize(cursor+1)
				history.append({"plan":result,"water_area":result.water.area,"site":first,"title":name_text,"values":requested_values})
				if history.size()>8:
					history.pop_front()
				cursor = history.size()-1
				_display()
	if queued:
		restoring = queued.record
		if restoring and restoring.data[2]==1:
			active = Plan.new()
		else:
			var ver: int = restoring.data[2] if restoring else int(queued.recipe.get("version",5))
			var next_plan: Geo = Geo.new() if ver==2 else (Hydro.new() if ver==3 else Island.new())
			if ver==5:
				next_plan = preload("../island/bedrock.gd").new()
			var seeds: Dictionary = restoring.data[10] if restoring else queued
			next_plan.coast_seed = seeds.coast_seed
			next_plan.geo_seed = seeds.geo_seed
			if next_plan is Hydro:
				next_plan.hydro_seed = seeds.hydro_seed
			if next_plan is Island:
				next_plan.character_seed = seeds.character_seed
			if not restoring and cursor>=0:
				next_plan.reuse = chart.plan
			active = next_plan
		submitted = queued
		requested_values = queued.settings
		var code := worker.start(active.generate.bind(queued.key,queued.settings))
		queued = {}
		if code!=OK:
			active = null
			status.text = "Could not start preview worker."
			if not restoring:
				_refresh()



func _remember() -> void:
	if cursor>=0:
		history[cursor].site = chart.site
		history[cursor].title = title.text
		history[cursor].plan.compact()


func move(delta: int) -> void:
	_remember()
	cursor += delta
	_display()


func _display() -> void:
	var item := history[cursor]
	var plan: Plan = item.plan
	plan.expand()
	title.text = item.title
	seed_input.text = str(plan.key)
	domains[0].text = str(plan.info.coast_seed) if plan.info.coast_seed!=plan.key else ""
	domains[1].text = str(plan.info.geo_seed) if plan.info.geo_seed!=plan.key else ""
	domains[2].text = str(plan.info.hydro_seed) if plan.info.hydro_seed!=plan.key else ""
	domains[3].text = str(plan.info.character_seed) if plan.info.character_seed!=plan.key else ""
	for j in sliders.size():
		sliders[j].value = item.values[j]*100
	chart.display(plan,item.site,mode.selected)
	summary.text = "%.2f km²    ·    %.2f × %.2f km"%[plan.info.area*1e-6,plan.info.width*.001,plan.info.length*.001]
	summary.text += "\n"+plan.description
	status.text = "%d sheltered starts   ·   %.0f m summit"%[plan.sites.size(),plan.info.summit.y-1]
	status.text += "\n%d channels   ·   %d inland basins"%[plan.streams.size(),plan.ponds.size()]
	_refresh()


func _refresh() -> void:
	var busy := active!=null or not queued.is_empty()
	previous.disabled = busy or cursor<=0
	next.disabled = busy or cursor>=history.size()-1
	explore.disabled = busy or cursor<0


func start() -> void:
	var world := World.new()
	var label := title.text.strip_edges()
	world.use_plan(chart.plan,label if label else "Salish %d"%chart.plan.key,chart.site)
	_launch(world,false)


func _launch(world: World, restore: bool) -> void:
	if game.production(world,restore):
		queue_free()
	else:
		status.text = "Cannot open island. Check save integrity and version."


func _catalog(row: HBoxContainer) -> void:
	var side := VBoxContainer.new()
	row.add_child(side)
	_label(side,"Saved islands",32)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(648,408)
	side.add_child(scroll)
	var entries := VBoxContainer.new()
	entries.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(entries)
	var root := ProjectSettings.globalize_path("user://islands/")
	var dir := DirAccess.open(root)
	if dir:
		for id in dir.get_directories():
			if not id.begins_with("isle_") or not id.is_valid_identifier():
				continue
			var store := Checkpoint.new()
			store.id = id
			store.directory = root+id+"/"
			if not FileAccess.file_exists(store.directory+"manifest"):
				continue
			var record := store.read_manifest(true)
			if record.is_empty() or not World.supports_island(record[2]):
				_label(entries,"Damaged or incompatible   ·   "+id,14)
				continue
			var data: Array = record[2]
			var line := HBoxContainer.new()
			entries.add_child(line)
			var path := store.directory+"chart.png"
			if FileAccess.file_exists(path):
				var image := Image.load_from_file(path)
				if image:
					var thumb := TextureRect.new()
					thumb.texture = ImageTexture.create_from_image(image)
					line.add_child(thumb)
			var date := Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(store.directory+"manifest"),true)
			_label(line,"%s   ·   %d\n%s UTC"%[data[8],data[3],date]).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_button(line,"Load",_queue.bind(data[3],data[9],{"id":id,"data":data}))
	if not entries.get_child_count():
		_label(entries,"No islands saved yet. Use F5 while exploring.")
	side.add_child(status)
	_button(side,"Main menu",close)


func close() -> void:
	if active:
		active.cancelled = true
	queued.clear()
	game.menu()
	queue_free()


func _exit_tree() -> void:
	if worker.is_started():
		active.cancelled = true
		worker.wait_to_finish()
	for control: Control in [chart,seed_input,title,summary,mode,advanced,gallery]:
		if not control.is_inside_tree() and not control.get_parent():
			control.free()


func _shelf(label: String) -> VBoxContainer:
	for child in gallery.get_children():
		gallery.remove_child(child)
		child.queue_free()
	builder.hide()
	gallery.show()
	var bar := HBoxContainer.new()
	gallery.add_child(bar)
	_label(bar,label,25)
	_button(bar,"Back to chart",back)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(944,498)
	gallery.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	return list


func back() -> void:
	gallery.hide()
	builder.show()


func compare() -> void:
	if active or queued or cursor<0:
		return
	history[cursor].title = title.text
	var grid := GridContainer.new()
	grid.columns = 3
	_shelf("Recent charts").add_child(grid)
	for j in history.size():
		var item := history[j]
		var p: Island = item.plan
		var column := VBoxContainer.new()
		grid.add_child(column)
		var thumb := p.chart.duplicate()
		thumb.resize(294,294,Image.INTERPOLATE_LANCZOS)
		var image := TextureRect.new()
		image.texture = ImageTexture.create_from_image(thumb)
		column.add_child(image)
		_label(column,"%d   ·   %s\n%.2f km²   ·   %d × %d m   ·   %.0f m\n%d bays   ·   %d waterfront sites\n%.1f ha farm   ·   %.2f ha fresh"%[
			p.key,p.description,p.info.area*1e-6,p.info.width,p.info.length,p.info.summit.y-1,
			p.info.bays,p.access.villages,p.access.arable*.0064,item.water_area*.0001],15)
		_button(column,"Select  ·  "+item.title.left(20),func() -> void:
			back()
			move(j-cursor),j==cursor)


func favorite() -> void:
	if active or queued or cursor<0:
		return
	var flags := []
	for check in locks:
		flags.append(check.button_pressed)
	var r := Recipes.make(chart.plan,title.text.strip_edges(),flags,chart.site)
	status.text = "Recipe saved." if Recipes.save(r) else "Cannot save recipe. Check the name and disk."


func recipes() -> void:
	if active or queued:
		return
	var list := _shelf("Saved recipes")
	_button(list,"Import JSON…",_dialog.bind({}))
	var folder := DirAccess.open(Recipes.DIRECTORY)
	if not folder:
		return
	for file in folder.get_files():
		if not file.ends_with(".json"):
			continue
		var path := Recipes.DIRECTORY+file
		var r := Recipes.read(path)
		if not r:
			_label(list,"Damaged or unsupported   ·   "+file)
			continue
		var line := HBoxContainer.new()
		list.add_child(line)
		var image := TextureRect.new()
		image.texture = ImageTexture.create_from_image(Image.create_from_data(Recipes.SIDE,Recipes.SIDE,false,
			Image.FORMAT_RGB8,Marshalls.base64_to_raw(r.thumbnail)))
		line.add_child(image)
		var box := VBoxContainer.new()
		line.add_child(box)
		var field := LineEdit.new()
		field.max_length = 32
		field.text = r.name
		box.add_child(field)
		_label(box,"%d   ·   %s"%[r.seed,r.summary],15)
		var bar := HBoxContainer.new()
		box.add_child(bar)
		_button(bar,"Load",load_recipe.bind(r))
		_button(bar,"Rename",_rename.bind(r,field,path))
		_button(bar,"Duplicate",_rename.bind(r,field,""))
		_button(bar,"Export…",_dialog.bind(r))


func _rename(r: Dictionary, field: LineEdit, path: String) -> void:
	var copy := r.duplicate()
	copy.name = field.text.strip_edges()
	if Recipes.save(copy,path):
		recipes()
	else:
		back()
		status.text = "Could not save recipe."


func load_recipe(r: Dictionary, importing := false) -> void:
	back()
	for j in 4:
		domains[j].text = str(r.domains[j])
	_queue(r.seed,r.settings,{},r,importing)
	_refresh()


func _dialog(r: Dictionary) -> void:
	var dialog := FileDialog.new()
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if r else FileDialog.FILE_MODE_OPEN_FILE
	dialog.add_filter("*.json","Island recipe")
	add_child(dialog)
	dialog.file_selected.connect(func(path: String) -> void:
		back()
		if r:
			status.text = "Exported." if Recipes.save(r,path) else "Export failed."
		else:
			var data := Recipes.read(path)
			if data:
				load_recipe(data,true)
			else:
				status.text = "Invalid or unsupported recipe.")
	dialog.visibility_changed.connect(func() -> void:
		if not dialog.visible:
			dialog.queue_free())
	dialog.popup_centered_ratio(.75)
