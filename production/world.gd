extends RefCounted

const VERSION := 1
const GENERATOR := 2
const STEP := 0.5
const SYSTEMS := ["shape","elevation","geology","coastline","erosion","moisture","temperature",
	"soil","forest","tree","vegetation","rocks","agriculture","roads","settlements","decoration"]
var bounds := AABB(Vector3(-2048,-96,-2048),Vector3(4096,320,4096))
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


func metadata() -> Array:
	return [VERSION,"synthetic",GENERATOR,key,bounds,STEP,16,1]


func identifier() -> String:
	return "test_"+str(key).replace("-","n")


static func contains(area: AABB, p: Vector3) -> bool:
	return area.has_point(p) and p.x<area.end.x and p.y<area.end.y and p.z<area.end.z
