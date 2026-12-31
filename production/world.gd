extends RefCounted

const VERSION := 1
const GENERATOR := 2
const STEP := 0.5
const SYSTEMS := ["shape","elevation","geology","coastline","erosion","moisture","temperature",
	"soil","forest","tree","vegetation","rocks","agriculture","roads","settlements","decoration"]
var bounds := AABB(Vector3(-2048,-96,-2048),Vector3(4096,320,4096))
const ISLAND_VERSION := 5
var plan: RefCounted
var title := ""
var uid := ""
var site := 0
var key: int
var distance := 256
var mesh_edge := 32
var band := 64
var facets := 0.28


func _init(world_seed := 155) -> void:
	key = world_seed


func derive(system: String, index := 0) -> int:
	return ("%d/%s/%d" % [key,system,index]).sha256_text().left(8).hex_to_int()


static func cell(p: Vector3) -> Vector3i:
	return Vector3i((p/STEP).floor())


static func block(v: Vector3i, edge := 16) -> Vector3i:
	return Vector3i((Vector3(v)/edge).floor())


static func supports_island(data: Array) -> bool:
	if data.size()!=13 or data[0]!=VERSION or data[1]!="salish" or not data[2] is int:
		return false
	if not data[3] is int or not data[4] is AABB or data[5]!=STEP or data[6]!=16 or data[7]!=1:
		return false
	if not data[8] is String or not data[9] is Array or not data[10] is Dictionary or not data[11] is int or not data[12] is Array:
		return false
	var counts := {1:7,2:16,3:22,4:34,ISLAND_VERSION:34}
	var version: int = data[2]
	if counts.get(version,-1)!=data[9].size():
		return false
	var fields: Dictionary = data[10]
	if version>=2 and (not fields.get("coast_seed") is int or not fields.get("geo_seed") is int):
		return false
	if version>=3 and not fields.get("hydro_seed") is int:
		return false
	return version<4 or fields.get("character_seed") is int


func use_plan(value: RefCounted, name: String, start := 0, saved_id := "") -> void:
	plan = value
	key = plan.key
	title = name
	site = start
	distance = 1024
	uid = saved_id if saved_id else "isle_"+Crypto.new().generate_random_bytes(16).hex_encode()


func metadata() -> Array:
	if plan:
		return [VERSION,"salish",plan.version,key,bounds,STEP,16,1,title,plan.settings,plan.info,site,plan.harbors]
	return [VERSION,"synthetic",GENERATOR,key,bounds,STEP,16,1]


func identifier() -> String:
	if plan:
		return uid
	return "test_"+str(key).replace("-","n")


static func contains(area: AABB, p: Vector3) -> bool:
	return area.has_point(p) and p.x<area.end.x and p.y<area.end.y and p.z<area.end.z
