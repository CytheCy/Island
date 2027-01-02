extends SceneTree
## Retain byte streams for a cross-checkout cmp, including uniform buffers.
const Field = preload("../../island/field.gd")
const PLANS := [preload("../../island/plan.gd"),preload("../../island/geology.gd"),
	preload("../../island/hydrology.gd"),preload("../../island/character.gd"),preload("../../island/bedrock.gd")]
var raw: FileAccess
var blocks := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size()==1 and args[0].is_valid_identifier())
	DirAccess.make_dir_recursive_absolute("res://benchmarks/world")
	raw = FileAccess.open("res://benchmarks/world/"+args[0]+".bin",FileAccess.WRITE)
	for index in PLANS.size():
		var seeds := [155,158] if index<3 else [155,158,845305,845306,845310,845530,845571,845643,845626,723520]
		for key: int in seeds:
			var plan: RefCounted = PLANS[index].new()
			assert(plan.generate(key))
			var start := Time.get_ticks_usec()
			var gen := Field.new().island(plan)
			var build := Time.get_ticks_usec()-start
			var cliff: Vector3 = plan.info.get("cliff",plan.sites[0])
			var sites := [cliff,plan.sites[0],plan.info.summit,Vector3(-16,0,16),
				Vector3(16,-80,-16),Vector3(-480,210,-128)]
			if index>=2:
				if plan.views.has("Pond"):
					sites.append(plan.views.Pond)
				if plan.views.has("Creek"):
					sites.append(plan.views.Creek)
			if key==845305:
				sites.append(Vector3(1520,28,-1648))
			for p: Vector3 in sites:
				for lod in 6:
					var anchor := Vector3i((p*2./(16<<lod)).floor())*(16<<lod)
					_dump(gen,anchor,lod,16)
					_dump(gen,anchor-Vector3i.ONE*(8<<lod),lod,17)
				_dump(gen,Vector3i(p*2.)-Vector3i.ONE*17,0,35)
			var timings := []
			for pos: Vector3 in [cliff,Vector3(-480,210,-128),Vector3(16,-80,-16)]:
				var buffer := VoxelBuffer.new()
				buffer.create(35,35,35)
				var origin := Vector3i(pos*2.)-Vector3i.ONE*17
				for cache: bool in [true,false]:
					gen.use_xz_caching = cache
					start = Time.get_ticks_usec()
					for j in 5:
						gen.generate_block(buffer,origin,0)
					timings.append((Time.get_ticks_usec()-start)*.0002)
			print("FIELD ",index+1," ",key," build_us ",build," cliff/air/deep on/off ms ",timings)
	raw.close()
	print("PASS ",blocks," blocks")
	quit()


func _dump(gen: VoxelGeneratorGraph, origin: Vector3i, lod: int, edge: int) -> void:
	var buffer := VoxelBuffer.new()
	buffer.create(edge,edge,edge)
	gen.generate_block(buffer,origin,lod)
	for channel: int in [VoxelBuffer.CHANNEL_SDF,VoxelBuffer.CHANNEL_INDICES,VoxelBuffer.CHANNEL_WEIGHTS]:
		buffer.decompress_channel(channel)
		var bytes := buffer.get_channel_as_byte_array(channel)
		assert(bytes.size()>=edge**3)
		raw.store_buffer(bytes)
	blocks += 1
