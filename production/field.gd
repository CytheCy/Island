extends RefCounted
## Build a native graph once. All geography below is in meters.
var generator := VoxelGeneratorGraph.new()
var graph := generator.get_main_function()
var nodes: Dictionary[String,int] = {}


func expression(key: String, formula: String, inputs: PackedStringArray) -> void:
	var id := graph.create_node(VoxelGraphFunction.NODE_EXPRESSION, Vector2.ZERO)
	graph.set_node_param(id, 0, formula)
	graph.set_expression_node_inputs(id, inputs)
	for i in inputs.size():
		graph.add_connection(nodes[inputs[i]], 0, id, i)
	nodes[key] = id


func output(key: String, kind: int) -> void:
	graph.add_connection(nodes[key], 0, graph.create_node(kind,Vector2.ZERO), 0)


func build(phase_seed: int) -> VoxelGeneratorGraph:
	for axis: String in ["x","y","z"]:
		nodes["v"] = graph.create_node(VoxelGraphFunction.NODE_INPUT_X+"xyz".find(axis),Vector2.ZERO)
		expression(axis,"v*0.5",["v"])
	var phase := str(phase_seed%65536*0.00009587)
	expression("wave","sin(x*0.039+z*0.023+"+phase+")+0.4*sin(z*0.091-x*0.027)",["x","z"])
	expression("plain","12.2+clamp((x*x+z*z-900)/3500,0,1)*(wave*4+3*sin(x*0.014))",["x","z","wave"])
	expression("peak","max(0,180-sqrt((x-860)^2+(z-780)^2)*0.84)",["x","z"])
	expression("shelf","clamp((x-48)*0.4,0,1)*clamp((148-x)*0.05,0,1)*clamp((80-abs(z))*0.04,0,1)",["x","z"])
	expression("pit","clamp(65-3*sqrt((x+160)^2+(z-42)^2),0,54)",["x","z"])
	expression("h","max(0-16,min(plain+peak+shelf*34,(z+104+wave*4)*0.22+shelf*30))-pit",["plain","peak","shelf","z","wave","pit"])
	expression("tube","min(55-abs(z),3.5-sqrt((x-16)^2+(y-6)^2))",["x","y","z"])
	expression("cave","min(16-abs(z),6-sqrt((x-50)^2+(y-22)^2))",["x","y","z"])
	expression("d","max(max(tube,cave),y-h)*2",["tube","cave","y","h"])
	expression("soil","1+clamp(floor(h-y+0.25),0,3)",["h","y"])
	expression("ground","lerp(soil,5+clamp(floor(wave+1),0,1),clamp(floor(4-h),0,1))",["soil","h","wave"])
	expression("mat","max(ground,clamp(floor(max(h-32,h-y-4)),0,1)*7+clamp(floor(h-y-8),0,1)+clamp(floor(0-90-y),0,1))",["ground","h","y"])
	output("d",VoxelGraphFunction.NODE_OUTPUT_SDF)
	output("mat",VoxelGraphFunction.NODE_OUTPUT_SINGLE_TEXTURE)
	var result := generator.compile()
	if not result.success:
		push_error(str(result))
	return generator
