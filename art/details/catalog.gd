extends RefCounted
## Append only. Address and palette choices are independent of mesh tessellation.
enum { PEBBLE, FLAT, ANGULAR, SHARD, EMBEDDED, GRAVEL, SOIL, CHIP, SHELL, WORN,
	GLASS, DRIFT, TWIG, BARK, LEAF, NEEDLES, CONE, MOSS, DUFF }
const NAMES := ["Pebble","Beach stone","Angular stone","Fracture","Embedded rock","Gravel",
	"Soil","Shell chip","Shell","Worn shell","Sea glass","Driftwood","Twig","Bark","Leaf",
	"Needles","Pinecone","Moss","Organic debris"]
const GROUP := ["Stone","Stone","Stone","Stone","Stone","Gravel","Organic","Shell","Shell",
	"Shell","Shell","Organic","Organic","Organic","Organic","Organic","Organic","Moss","Organic"]
# Length in centimeters. Gravel and needles describe the entire spray.
const CM := [[3,10],[10,25],[7,25],[5,19],[10,40],[7,13],[2,15],[1,5],[3,15],[3,9],
	[2,5],[10,80],[5,35],[3,25],[4,20],[6,13],[3,12],[5,50],[4,19]]
const MINERAL := ["81878b","616a75","454950","917867","72818d","c7bba5","a29686","996656"]
const NACRE := ["dfd3b9","e4ddcf","c7c3bb","b49b82","baa5ab"]
const EARTH := ["724b34","815838","977052","513c30"]
const WOOD := ["86684b","735842","b39b7c","998675"]
const VARIANTS := 3


static func tint(kind: int, shape: int, rng: RandomNumberGenerator, hardness := .5, wet := false) -> Color:
	var palette := MINERAL
	match kind:
		SHELL, CHIP, WORN:
			palette = ["3b4051","555369","484b62"] if shape==1 and kind==SHELL else NACRE
		GLASS: palette = ["508d82","688d86","7797a1"]
		SOIL, CONE, DUFF: palette = EARTH
		DRIFT, TWIG, BARK: palette = WOOD
		LEAF, NEEDLES: palette = ["a56735","ac843f","8a742f","844329","796a39"]
		MOSS: palette = ["788b42","566f36","738442","64793a"]
	var i := rng.randi_range(0,palette.size()-1)
	if kind<=GRAVEL and (i==7 or rng.randf()<.36):
		i = rng.randi_range(0,2) if rng.randf()<hardness else rng.randi_range(3,6)
	return Color(palette[i]).darkened(rng.randf_range(.14,.3) if wet else rng.randf_range(0.,.12))


static func basis(normal: Vector3, angle: float, length: float, rng: RandomNumberGenerator) -> Basis:
	var x := Vector3(cos(angle),0,sin(angle)).slide(normal).normalized()
	return Basis(x,normal,x.cross(normal)).scaled_local(Vector3(1,rng.randf_range(.78,1.16),rng.randf_range(.74,1.12))*length)


static func burial(kind: int, length: float, fraction: float) -> float:
	if kind==EMBEDDED:
		return length*(.115+.08*fraction)
	if kind in [TWIG,DRIFT,BARK,LEAF,NEEDLES,DUFF]:
		return length*(.002+.012*fraction)
	if kind in [CHIP,SHELL,WORN]:
		return length*(.025+.029*fraction)
	return length*(.014+.049*fraction)
