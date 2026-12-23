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


func build(world_seed: int, cubes: bool) -> VoxelGeneratorGraph:
	for axis: String in ["x","y","z"]:
		nodes["v"] = graph.create_node(VoxelGraphFunction.NODE_INPUT_X + "xyz".find(axis),Vector2.ZERO)
		expression(axis,"v*0.5",["v"])
	var phase := str(posmod(world_seed,997)*0.031)
	expression("wave","sin(x*0.12+z*0.08+"+phase+")+0.5*sin(z*0.24-x*0.16)",["x","z"])
	expression("coast","z+48-28*clamp(1-x*x/1500,0,1)+2*wave",["x","z","wave"])
	expression("ridge","clamp((x-12)*0.12,0,1)*clamp((68-x)*0.08,0,1)",["x"])
	expression("peak","max(0,36-sqrt((x-38)^2+(z-34)^2)*0.95+wave*2)",["x","z","wave"])
	expression("bowl","max(0,5-0.04*((x+32)^2+(z-30)^2))",["x","z"])
	expression("hill","11+wave*2+3*sin(x*0.07)+ridge*9+peak-bowl+ridge*abs(1.6*sin(0.54*x+0.39*z)+sin(z*0.83)) -5*clamp(1-(x+10)^2/200,0,1)",["x","z","wave","ridge","peak","bowl"])
	expression("meadow","clamp(2-(x*x+(z-12)^2)/200,0,1)",["x","z"])
	expression("h","max(0-9,min(lerp(hill,7+wave*0.3,meadow),(0.23+ridge*4)*coast))",["hill","wave","meadow","coast","ridge"])
	# A gallery bored into the headland and a projecting shelf above the surf.
	expression("gallery","min(10-z,3.6+wave*0.25-sqrt((x-32)^2+(y-6)^2))",["x","y","z","wave"])
	expression("notch","min(5-abs(y-4),6-coast)-18*(1-ridge)",["y","coast","ridge"])
	expression("d","max(max(gallery,notch),y-h)",["gallery","notch","y","h"])
	# Integer bands follow the uncarved surface, so digging exposes the strata.
	expression("soil","1+clamp(floor(h-y+0.35),0,3)",["h","y"])
	expression("beach","5+clamp(floor(wave+0.45),0,1)",["wave"])
	expression("mat","lerp(lerp(soil,beach,clamp(floor(3.3-h),0,1)),4,clamp(floor(max(h-23,ridge*2-coast*0.06)),0,1))",["soil","beach","h","ridge","coast"])
	if cubes:
		expression("block","mat*clamp(floor(1-d),0,1)",["mat","d"])
		# v1.7 omits NODE_OUTPUT_TYPE from the exposed enum.
		output("block",44)
	else:
		expression("sdf","d*2",["d"])
		output("sdf",VoxelGraphFunction.NODE_OUTPUT_SDF)
		output("mat",VoxelGraphFunction.NODE_OUTPUT_SINGLE_TEXTURE)
	var result := generator.compile()
	if not result.success:
		push_error(str(result))
	return generator
