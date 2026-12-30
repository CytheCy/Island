extends RefCounted
## Display-space swatches. Rows follow the production registry, then dry, wet and sediment.
const SALISH := 5
const NAMES := ["Original Stage 3D","Natural Pacific Northwest","Cozy Storybook","Detailed Voxel","Painterly Hybrid","Salish"]
const LAND := [
	"",
	"000000 728452 694931 936343 ac6248 ccb38b 938677 808486 575f68 393d4a c3a15c 406743 937657",
	"000000 92aa56 865032 b47544 bf6d46 ddbf91 b19672 998676 716566 48404d dca954 527f52 b98252",
	"000000 769747 70402f 9e613b b85238 c8af86 988268 817e78 535a67 343544 c99b47 346955 a57956",
	"000000 809548 78452d 9e623e b86345 d2b78c a18c73 8b8782 596373 383745 d1a04d 426e4a a67e55",
	"000000 7e924c 684831 92633f a45e44 bfaa88 948779 83888b 57616d 373e48 c2a35f 456b3f 987853"
]
# Offshore, shallows, pond, stream, sky, horizon, haze, skylight, sunlight.
const AIR := [
	"",
	"19465b 448e87 214f58 428484 346faa e0e9e6 a6c3d5 adc7e0 ffe4c3",
	"226383 56a6a3 256679 52aaa5 549ad0 ffe6be f7d9ba cfdae4 ffd6a0",
	"164d6d 3ea59b 1b586f 319696 437fba f6eaca b8d8de b1cada ffdfb2",
	"1e526d 4ba49b 275664 42918f 397eaf ffe1b9 b5cfd5 b5c9e1 ffda99",
	"194964 458e89 235875 468c82 3475af e3eae7 acc9d9 b8cfe5 ffe1bb"
]
# Facets, saturation, contrast, roughness, ambient energy, sunlight, fog, shadow, blur.
const LIGHT := [[],[.22,.88,1.02,.93,.78,.41,.00081,.68,1.2],
	[.34,.94,.96,.98,.70,.43,.00094,.48,2.0],
	[.82,1.,1.07,.91,.73,.43,.00071,.8,.85],
	[.54,.97,1.03,.95,.76,.46,.00088,.62,1.6],
	[.42,.97,1.025,.95,.79,.43,.00078,.62,1.5]]
# Minimum, maximum, step. Values are relative to the selected art direction.
const LIMITS := {
	"Saturation":[0,1.6,.01],"Brightness":[.55,1.45,.01],"Contrast":[.5,1.5,.01],
	"Sun warmth":[0,2,.01],"Ambient light":[.3,1.7,.01],"Shadow intensity":[0,1.5,.01],
	"Fog density":[0,2,.01],"Haze warmth":[0,2,.01],"Faceting":[0,3,.01],
	"Regional variation":[0,2,.01],"Local variation":[0,2,.01],"Surface detail":[0,2,.01],
	"Detail scale":[.0625,.5,.0625],"Rock variation":[0,2,.01],"Grass variation":[0,2,.01],
	"Soil variation":[0,2,.01],"Water color":[0,2,.01],"Quality":[0,2,1]
}


# Only style 5 adds keys. Existing format-1 libraries retain their exact schema.
const EXTRA := {
	"Natural color":[0,2,.01],"Geometric detail":[0,2,.01],"Painterly variation":[0,2,.01],
	"Grass saturation":[0,2,.01],"Dry grass":[0,2,.01],"Rock warmth":[0,2,.01],
	"Soil contrast":[0,2,.01],"Sand warmth":[0,2,.01],"Ocean depth color":[0,2,.01],
	"Mainland visibility":[0,1,.01],"Mainland height":[.1,5,.1],"Mainland contrast":[0,2,.01],
	"Mainland fading":[0,2,.01],"Mainland bearing":[0,360,1],"Mainland span":[10,160,1],
	"Ridge complexity":[0,2,.01],"Layer separation":[0,2,.01],"Mainland blue":[0,2,.01]
}


const GROUND := {
	"Moisture influence":[0,2,.01],"Roughness":[.55,1.4,.01],
	"Transition width":[0,1,.01],"Surface relief":[0,2,.01]
}


static func limits(style: int) -> Dictionary:
	return LIMITS.merged(EXTRA).merged(GROUND) if style==SALISH else LIMITS


static func defaults(style := 0) -> Dictionary:
	var result := {}
	for key: String in limits(style):
		result[key] = 1.
	result["Detail scale"] = .125
	result.Quality = 2.
	if style==SALISH:
		result["Transition width"] = .65
		result["Mainland height"] = 2.7
		result["Mainland bearing"] = 90.
		result["Mainland span"] = 96.
		result["Mainland visibility"] = .8
	return result


static func swatches(row: String) -> PackedVector3Array:
	var colors := PackedVector3Array()
	for hex: String in row.split(" "):
		var c := Color(hex)
		colors.append(Vector3(c.r,c.g,c.b))
	return colors
