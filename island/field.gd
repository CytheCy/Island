extends "../production/field.gd"


func layer(key: String, samples: PackedFloat32Array, size := 512) -> void:
	var id := graph.create_node(VoxelGraphFunction.NODE_IMAGE_2D,Vector2.ZERO)
	graph.set_node_param(id,0,Image.create_from_data(size,size,false,Image.FORMAT_RF,samples.to_byte_array()))
	graph.set_node_param(id,1,1)
	graph.add_connection(nodes.u if size==512 else (nodes.fine_u if size==1024 else nodes.bed_u),0,id,0)
	graph.add_connection(nodes.v if size==512 else (nodes.fine_v if size==1024 else nodes.bed_v),0,id,1)
	nodes[key] = id


func island(plan: RefCounted) -> VoxelGeneratorGraph:
	for axis: String in ["x","y","z"]:
		nodes[axis] = graph.create_node(VoxelGraphFunction.NODE_INPUT_X+"xyz".find(axis),Vector2.ZERO)
	expression("u","x*0.0625+256",["x"])
	expression("v","z*0.0625+256",["z"])
	if plan.version>=2:
		expression("fine_u","u*2",["u"])
		expression("fine_v","v*2",["v"])
		if plan.version>=3:
			expression("bed_u","u*4",["u"])
			expression("bed_v","v*4",["v"])
			layer("h",plan.water.terrain(plan),2048)
			layer("deposit",plan.water.deposit,1024)
		else:
			layer("h",refine(plan.heights,plan.distance),1024)
	else:
		layer("h",plan.heights)
	layer("g",plan.grade)
	if plan.version>=2:
		_geology(plan)
	else:
		expression("d","y-h*2",["h","y"])
		expression("soil","1+clamp(floor(h-y*0.5+0.1),0,3)",["h","y"])
		expression("beach","5+clamp(floor(g*2.7),0,2)",["g"])
		expression("top","lerp(soil,beach,clamp(floor(4+g*3-h),0,1))",["soil","beach","g","h"])
		expression("mat","max(top,clamp(floor(max(min(g*5-3,52-h),h-y*0.5-4)),0,1)*7+clamp(floor(h-y*0.5-8),0,1)+clamp(floor(0-90-y*0.5),0,1))",["top","h","g","y"])
	output("d",VoxelGraphFunction.NODE_OUTPUT_SDF)
	if plan.version>=3:
		expression("alluvium","lerp(mat,4+clamp(floor(deposit*3+0.26),0,3),clamp(floor(abs(deposit)+0.38+joint*0.13),0,1)*clamp(floor(1.83-depth),0,1))",["mat","deposit","depth","joint"])
		output("alluvium",VoxelGraphFunction.NODE_OUTPUT_SINGLE_TEXTURE)
	else:
		output("mat",VoxelGraphFunction.NODE_OUTPUT_SINGLE_TEXTURE)
	var result := generator.compile()
	if not result.success:
		push_error(str(result))
	return generator


func _geology(plan: RefCounted) -> void:
	layer("cover",plan.soil)
	if plan.version==5:
		_bedrock(plan)
	else:
		_legacy(plan)
	expression("depth","h+ledge-y*0.5",["h","ledge","y"])
	expression("d","(seam-depth)*2",["seam","depth"])
	expression("soil","1+clamp(floor(1+(depth-0.64)*3.2/cover),0,3)",["depth","cover"])
	expression("beach","5+clamp(floor(g*2.7),0,2)",["g"])
	expression("top","lerp(soil,beach,clamp(floor(4+g*3-h),0,1))",["soil","beach","g","h"])
	expression("mat","max(top,clamp(floor(1+max(g-0.77,depth-cover)),0,1)*7+clamp(floor(depth-cover-1-cover*0.54),0,1)+clamp(floor(0-90-y*0.5),0,1))",["top","depth","g","cover","y"])


func _legacy(plan: RefCounted) -> void:
	# Broad tilted bedding cut by a second joint set. Keep sea-level crossings exact.
	if plan.version==4:
		expression("joint","sin(x*0.13+z*0.09+sin(z*0.21)+2*sin(x*0.018-z*0.03)+g*4)",["x","z","g"])
	else:
		expression("joint","sin(x*0.17+z*0.09+sin(z*0.21))",["x","z"])
	expression("bare","clamp((g-0.58)*2.6,0,1)*clamp((h-7)*0.22,0,1)",["g","h"])
	expression("ledge","(0.83*sin(h*0.62+x*0.019+z*0.013)+0.52*joint-0.54*max(0,1-abs(joint)*6))*bare",["bare","h","x","z","joint"])
	# Recess the weaker seam beneath the cap on rocky bluffs.
	expression("dip","sin(x*0.025-z*0.014)+sin(z*0.036+x*0.009)",["x","z"])
	if plan.version==4:
		expression("band","y*0.5-13-dip*2.3-joint*0.37",["y","joint","dip"])
		expression("seam","bare*max(0,2.5+dip-band*band*0.95)",["bare","band","dip"])
	else:
		expression("seam","bare*max(0,3.2+dip-abs(y*0.5-13-dip*2.3-joint*0.37)*1.92)",["bare","y","joint","dip"])


func _noise(key: String, domain: int, meters: float, along := "x", across := "z") -> void:
	var noise := ZN_FastNoiseLite.new()
	noise.seed = domain
	noise.period = meters*2.
	noise.fractal_octaves = 2 if key=="fold" else 1
	var id := graph.create_node(VoxelGraphFunction.NODE_FAST_NOISE_2D,Vector2.ZERO)
	graph.set_node_param(id,0,noise)
	graph.add_connection(nodes[along],0,id,0)
	graph.add_connection(nodes[across],0,id,1)
	nodes[key] = id


func _bedrock(plan: RefCounted) -> void:
	# Sample the same absolute fields at every LOD. Keep the water apron
	# quiet and attenuate relief along the planned summit approach.
	var resistance := PackedFloat32Array()
	var freedom := PackedFloat32Array()
	resistance.resize(512*512)
	freedom.resize(512*512)
	# Borrow packed arrays once. Avoid three dynamic property reads and
	# packed-array reference count changes for every regional sample.
	var districts: PackedByteArray = plan.district
	var fresh: PackedFloat32Array = plan.fresh_distance
	var streams: PackedFloat32Array = plan.stream_distance
	for i: int in plan.cells:
		resistance[i] = districts[i]/255.
		freedom[i] = smoothstep(10.,32.,minf(fresh[i],streams[i]))
	for p: Vector3 in plan.route:
		freedom[plan.index(Vector2(p.x,p.z))] *= .15
	for site: Vector3 in plan.sites:
		var center: int = plan.index(Vector2(site.x,site.z))
		for j in range(-2,3):
			for k in range(-2,3):
				freedom[center+j*512+k] = 0.
	layer("hard",resistance)
	layer("free",freedom)
	var domain := preload("../production/world.gd").new(plan.geo_seed)
	_noise("fold",domain.derive("rocks",1),52.)
	# Stretch the glacial grain along strike and bend it through the fold.
	var axis := Vector2.from_angle(plan.info.strike)
	expression("along","((0%+.7f)*x+(0%+.7f)*z)*0.51"%[axis.x,axis.y],["x","z"])
	expression("across","(0%+.7f)*z-(0%+.7f)*x+fold*5"%[axis.x,axis.y],["x","z","fold"])
	_noise("rib",domain.derive("rocks",2),20.,"along","across")
	_noise("grain",domain.derive("rocks",3),8.,"along","across")
	# In a soft district a crown is mostly smooth. Harder ridges carry
	# stronger inclined flanks. No phase uses the contour elevation.
	expression("bare","free*clamp((g-0.48)*2.35+fold*0.48,0,1)*clamp(h*0.22,0,1)",["free","g","fold","h"])
	expression("joint","rib+fold*0.31+grain*0.12",["rib","fold","grain"])
	expression("mass","clamp(0.52+hard*0.74+fold*0.65,0.15,1.4)",["hard","fold"])
	expression("split","max(0,1-abs(joint)*(2.3+hard))*clamp(0.45+fold-grain*0.48,0,1)",["joint","hard","fold","grain"])
	expression("dome","clamp(0.28+rib+fold*0.64,0,1)",["rib","fold"])
	expression("ledge","(1.65*fold+(2.1*dome+grain*0.38-0.85*split*split)*mass-0.42)*bare",["bare","fold","mass","dome","grain","split"])
	# A limited, dipping weak lens on resistant coastal faces. Using y
	# here allows multiple solid crossings, unlike a height displacement.
	expression("band","y*0.5-10-6*fold-1.8*rib",["y","fold","rib"])
	expression("seam","bare*clamp(0.11+hard*0.83+rib*0.69+fold*1.27,0,1)*max(0,4.45-band*band*0.55)",["bare","hard","rib","band","fold"])
	expression("skin","max(0.06,(1-0.86*bare*dome)*cover)",["cover","bare","dome"])
	expression("exposure","clamp((0.26*dome+0.13*grain-0.11)*bare+g,0,1)",["g","bare","dome","grain"])
	nodes.cover = nodes.skin
	nodes.g = nodes.exposure


# A clamped cubic half-step in each direction reduces the crease at grid lines.
# Linear at the coast, including the full support of the harbor landing probes.
static func refine(h: PackedFloat32Array, distance: PackedFloat32Array) -> PackedFloat32Array:
	var grid := PackedFloat32Array()
	grid.resize(1024*1024)
	for i in h.size():
		var j := (i>>9)*2048+(i%512)*2
		grid[j] = h[i]
		var b := h[i+1] if i%512<511 else h[i-511]
		grid[j+1] = (h[i]+b)*.5
		if distance[i]>64:
			grid[j+1] = clampf(grid[j+1]+(h[i]+b-h[i-1]-h[i+2])*.0625,minf(h[i],b),maxf(h[i],b))
	for i in h.size():
		var j := (i>>9)*2048+(i%512)*2
		for k in range(j,j+2):
			var a := grid[k]
			var b := grid[(k+2048)%1048576]
			var value := (a+b)*.5
			if distance[i]>64:
				value = clampf(value+(a+b-grid[k-2048]-grid[k+4096])*.0625,minf(a,b),maxf(a,b))
			grid[k+1024] = value
	return grid
