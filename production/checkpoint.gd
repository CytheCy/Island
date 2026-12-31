extends RefCounted
## Each session streams into a private working database. Only publish a closed
## copy after native writes complete. The manifest is the commit point.
const World = preload("world.gd")
const FORMAT := 1
var directory: String
var id: String
var configuration: Array
var working: String
var water_bits := PackedByteArray()
var pose: Array = []
var error := ""


func open(world: World, identifier: String, restore: bool) -> bool:
	if not identifier.is_valid_identifier():
		return false
	id = identifier
	configuration = world.metadata()
	directory = ProjectSettings.globalize_path("user://islands/"+id+"/")
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:
		error = "Cannot open world folder"
		return false
	_clear_scratch()
	working = directory+"work-%d-%d.sqlite" % [OS.get_process_id(),Time.get_ticks_usec()]
	if not FileAccess.file_exists(directory+"manifest"):
		if restore:
			error = "No checkpoint"
		return not restore
	var data := read_manifest()
	if data.is_empty():
		return false
	if restore:
		if DirAccess.copy_absolute(directory+data[3],working)!=OK or FileAccess.get_sha256(working)!=data[4]:
			error = "Could not restore terrain"
			return false
		pose = data[5]
		if data.size()==7:
			water_bits = data[6]
	return true


func read_manifest(catalog := false) -> Array:
	error = "Damaged checkpoint"
	var file := FileAccess.open(directory+"manifest",FileAccess.READ)
	if not file or file.get_length()>65536 or file.get_length()<=64:
		return []
	var digest := file.get_buffer(64).get_string_from_ascii()
	var bytes := file.get_buffer(file.get_length()-64)
	if bytes.hex_encode().sha256_text()!=digest:
		return []
	var record: Variant = bytes_to_var(bytes)
	if not record is Array or record.size() not in [6,7]:
		return []
	if record.size()==7 and (not record[6] is PackedByteArray or not record[2] is Array or record[2].size()<3 or record[2][1]!="salish" or record[2][2] not in [3,4,5]):
		return []
	if record[0]!=FORMAT or record[1]!=id or not record[2] is Array or (not catalog and record[2]!=configuration):
		error = "Incompatible world, generator or format"
		return []
	if record[3] not in ["a.sqlite","b.sqlite"] or not record[4] is String or record[4].length()!=64:
		return []
	if catalog:
		return record
	if FileAccess.get_sha256(directory+record[3])!=record[4]:
		return []
	var player: Variant = record[5]
	if not player is Array or player.size()!=3 or not player[0] is Vector3 or not player[1] is Vector3 or not player[2] is Vector3:
		return []
	if not player[0].is_finite() or not player[1].is_finite() or not player[2].is_finite() or not World.contains(configuration[4],player[0]):
		return []
	error = ""
	return record


func commit(player: Array) -> bool:
	var slot := "a.sqlite"
	if FileAccess.file_exists(directory+"manifest"):
		var old := read_manifest()
		if old.is_empty():
			return false
		if old[3]==slot:
			slot = "b.sqlite"
	error = "Checkpoint write failed"
	var hash_value := FileAccess.get_sha256(working)
	if hash_value.is_empty() or DirAccess.copy_absolute(working,directory+slot)!=OK:
		return false
	if FileAccess.get_sha256(directory+slot)!=hash_value:
		return false
	var record := [FORMAT,id,configuration,slot,hash_value,player]
	if configuration[1]=="salish" and configuration[2] in [3,4,5]:
		record.append(water_bits)
	var bytes := var_to_bytes(record)
	if bytes.size()>65536-64:
		return false
	var file := FileAccess.open(directory+"pending",FileAccess.WRITE)
	if not file or not file.store_buffer(bytes.hex_encode().sha256_text().to_ascii_buffer()) or not file.store_buffer(bytes):
		return false
	file.flush()
	var success := file.get_error()==OK
	file.close()
	if not success or DirAccess.rename_absolute(directory+"pending",directory+"manifest")!=OK:
		return false
	error = ""
	return true


# Retire scratch databases left by closed instances. Never touch published slots.
func _clear_scratch() -> void:
	var dir := DirAccess.open(directory)
	for name in dir.get_files():
		if name.begins_with("work-") and name.ends_with(".sqlite"):
			var pid := name.get_slice("-",1)
			if OS.get_name()=="Linux" and pid.is_valid_int() and not DirAccess.dir_exists_absolute("/proc/"+pid):
				dir.remove(name)
