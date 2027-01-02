extends SceneTree
## Substitution controls are diagnostic only. No terrain instance uses these
## graphs. They share the same sample sites but not the same output.
class Probe extends "../../island/field.gd":
	var omit := ""

	func _noise(key: String, domain: int, meters: float, along := "x", across := "z") -> void:
		if omit=="noise" or omit==key:
			expression(key,"x*0.00002",["x"])
		else:
			super._noise(key,domain,meters,along,across)

	func layer(key: String, samples: PackedFloat32Array, size := 512) -> void:
		if omit==key or (omit=="regional" and key in ["hard","free"]) or (omit=="maps" and key!="h"):
			expression(key,"0.5+x*0.00002",["x"])
		else:
			super.layer(key,samples,size)

	func output(key: String, kind: int) -> void:
		if omit!="material" or kind!=VoxelGraphFunction.NODE_OUTPUT_SINGLE_TEXTURE:
			super.output(key,kind)


func _initialize() -> void:
	var plan := preload("../../island/bedrock.gd").new()
	assert(plan.generate(845305))
	var buf := VoxelBuffer.new()
	buf.create(35,35,35)
	var origin := Vector3i(plan.info.cliff*2.)-Vector3i.ONE*17
	for control: String in ["full","fold","rib","grain","noise","hard","free","deposit","cover","g","regional","maps","material","no_map","no_cache","repeat"]:
		var probe := Probe.new()
		probe.omit = control
		var gen := probe.island(plan)
		gen.use_optimized_execution_map = control!="no_map"
		gen.use_xz_caching = control!="no_cache"
		var times: Array[int] = []
		for i in 21:
			var start := Time.get_ticks_usec()
			gen.generate_block(buf,origin,0)
			if i:
				times.append(Time.get_ticks_usec()-start)
		times.sort()
		print("COST ",control," us ",times[9]," p95 ",times[18])
	print("COST PASS")
	quit()
