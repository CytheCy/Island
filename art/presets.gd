extends RefCounted
## Only scalar JSON controls enter the renderer. No paths or resources in preset data.
const Styles = preload("styles.gd")
const LIBRARY := "user://art-presets.json"
const MAX_ITEMS := 80
const MAX_BYTES := 4096
var items := {}
var error := ""


static func valid_name(title: String) -> bool:
	return title==title.strip_edges() and title.length()>=1 and title.length()<=32 and title.is_valid_filename()


static func valid(data: Variant) -> bool:
	if not data is Dictionary or data.size()!=4 or data.get("format")!=1:
		return false
	if not data.get("name") is String or not valid_name(data.name):
		return false
	if typeof(data.get("style")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(data.style) or data.style<1 or data.style>=Styles.NAMES.size() or data.style!=floor(data.style):
		return false
	var schema := Styles.limits(int(data.style))
	if not data.get("values") is Dictionary:
		return false
	# The exact 4A.1 key set remains a valid format-1 document.
	if data.style==5 and data.values.size()==schema.size()-Styles.GROUND.size():
		schema = Styles.LIMITS.merged(Styles.EXTRA)
	if data.values.size()!=schema.size():
		return false
	for key: String in schema:
		var v: Variant = data.values.get(key)
		var limits: Array = schema[key]
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v) or v<limits[0] or v>limits[1]:
			return false
		if not is_equal_approx(float(v),snappedf(v,limits[2])):
			return false
	return true


static func read_json(path: String, limit: int) -> Variant:
	var file := FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()>limit:
		return null
	var json := JSON.new()
	if json.parse(file.get_as_text())!=OK:
		return null
	return json.data


func load_library() -> void:
	if not FileAccess.file_exists(LIBRARY):
		return
	var list: Variant = read_json(LIBRARY,MAX_ITEMS*MAX_BYTES)
	if not list is Array or list.size()>MAX_ITEMS:
		error = "Unreadable library"
		return
	for data: Variant in list:
		if valid(data):
			items[data.name] = data


func store(data: Variant, replace := "") -> bool:
	if not valid(data):
		error = "Check name and preset values"
		return false
	if replace!=data.name and items.has(data.name):
		error = "Name taken · choose another"
		return false
	var updated := items.duplicate()
	updated.erase(replace)
	updated[data.name] = data.duplicate(true)
	if updated.size()>MAX_ITEMS:
		error = "Library full"
		return false
	if not _write(LIBRARY,updated.values()):
		return false
	items = updated
	return true


func copy(source: String, title: String, rename := false) -> bool:
	if not items.has(source):
		error = "Choose a saved preset"
		return false
	var data: Dictionary = items[source].duplicate(true)
	data.name = title
	return store(data,source if rename else "")


func export_file(path: String, data: Dictionary) -> bool:
	if not valid(data) or path.get_extension().to_lower()!="json":
		error = "Use a named preset and .json"
		return false
	return _write(path,data)


func _write(path: String, data: Variant) -> bool:
	var dest := ProjectSettings.globalize_path(path)
	var temp := dest+".tmp-"+str(OS.get_process_id())
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file and file.store_string(JSON.stringify(data)):
		file.flush()
		var ok := file.get_error()==OK
		file.close()
		if ok and DirAccess.rename_absolute(temp,dest)==OK:
			error = ""
			return true
	DirAccess.remove_absolute(temp)
	error = "Could not write preset"
	return false
