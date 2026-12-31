extends RefCounted
## Portable JSON only. Thumbnails are fixed-size raw RGB to bound decoding.
const Island = preload("character.gd")
const DIRECTORY := "user://recipes/"
const SIDE := 112
const LIMIT := 98304


static func make(plan: Island, title: String, locks: Array, site: int) -> Dictionary:
	var image := plan.chart.duplicate()
	image.resize(SIDE,SIDE,Image.INTERPOLATE_LANCZOS)
	return {"format":1,"generator":"salish","version":plan.version,"name":title,"seed":plan.key,
		"domains":[plan.coast_seed,plan.geo_seed,plan.hydro_seed,plan.character_seed],
		"settings":plan.settings.duplicate(),"locks":locks.duplicate(),"site":site,
		"thumbnail":Marshalls.raw_to_base64(image.get_data()),
		"summary":"%s · %.2f km² · %.0f m · %d m² fresh"%[plan.description,plan.info.area*1e-6,
			plan.info.summit.y-1,plan.water.area],"chart":plan.chart.get_data().hex_encode().sha256_text()}


static func integer(v: Variant) -> bool:
	return typeof(v) in [TYPE_INT,TYPE_FLOAT] and is_finite(v) and v>=-2147483648 and v<=2147483647 and v==floor(v)


static func valid(r: Dictionary) -> bool:
	if not r.get("generator") is String or r.generator!="salish":
		return false
	if not integer(r.get("version")) or int(r.version) not in [4,5] or not integer(r.get("format")) or r.format!=1:
		return false
	for k: String in ["name","thumbnail","summary","chart"]:
		if not r.get(k) is String:
			return false
	if not r.name.strip_edges() or r.name.length()>32 or r.summary.length()>180 or r.chart.length()!=64 or not r.chart.is_valid_hex_number(false):
		return false
	if not integer(r.get("seed")) or not integer(r.get("site")) or r.site<0 or r.site>255:
		return false
	for k: String in ["domains","settings","locks"]:
		if not r.get(k) is Array:
			return false
	if r.domains.size()!=4 or r.settings.size()!=Island.LABELS.size() or r.locks.size()!=4+Island.LABELS.size():
		return false
	for s: Variant in r.domains:
		if not integer(s):
			return false
	for v: Variant in r.settings:
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(v) or v<0 or v>1:
			return false
	for lock: Variant in r.locks:
		if not lock is bool:
			return false
	return r.thumbnail.length()==SIDE*SIDE*4 and Marshalls.base64_to_raw(r.thumbnail).size()==SIDE*SIDE*3


static func read(path: String) -> Dictionary:
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>LIMIT:
		return {}
	var r: Variant = JSON.parse_string(f.get_as_text())
	if not r is Dictionary or not valid(r):
		return {}
	for j in 4:
		r.domains[j] = int(r.domains[j])
	r.seed = int(r.seed)
	r.site = int(r.site)
	return r


static func save(r: Dictionary, path := "") -> bool:
	if not valid(r):
		return false
	if not path:
		DirAccess.make_dir_recursive_absolute(DIRECTORY)
		path = DIRECTORY+Crypto.new().generate_random_bytes(16).hex_encode()+".json"
	var data := JSON.stringify(r,"\t",true,true)
	if data.to_utf8_buffer().size()>LIMIT:
		return false
	var temp := path+"."+Crypto.new().generate_random_bytes(6).hex_encode()+".tmp"
	var f := FileAccess.open(temp,FileAccess.WRITE)
	if not f:
		return false
	var written := f.store_string(data)
	f.flush()
	var ok := written and f.get_error()==OK
	f.close()
	if ok and DirAccess.rename_absolute(temp,path)==OK:
		return true
	DirAccess.remove_absolute(temp)
	return false
