extends RefCounted

const NAMES := ["Air","Grass-covered soil","Topsoil","Subsoil","Clay","Sand","Gravel","Weathered rock","Solid rock","Bedrock"]
const COLORS := ["000000","95ae5b","815537","ae7450","a86041","e7c891","ab9985","928879","787674","504f54"]
const HARDNESS := [0,1,1,2,3,1,2,5,8,10]


static func properties(id: int) -> Dictionary:
	return {"name":NAMES[id],"color":Color(COLORS[id]),"hardness":HARDNESS[id],
		"vegetation":id in [1,2,3],"excavatable":id>0 and id<9}


static func surface(facets: float) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("ground.gdshader")
	result.set_shader_parameter("facets",facets)
	var colors := PackedVector3Array()
	for hex: String in COLORS:
		var c := Color(hex)
		colors.append(Vector3(c.r,c.g,c.b))
	result.set_shader_parameter("palette",colors)
	return result
