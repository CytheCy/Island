extends SceneTree
## Locate examples in the real graph. The 8 m plan alone cannot tell us
## whether a dipping lens leaves clear air under solid stone.
const Plan = preload("../island/bedrock.gd")
const Field = preload("../island/field.gd")

func _initialize() -> void:
	for value in OS.get_cmdline_user_args():
		var plan := Plan.new()
		assert(plan.generate(int(value)))
		var gen := Field.new().island(plan)
		var count := 0
		var widest := 0
		var example := Vector3.ZERO
		var sample := VoxelBuffer.new()
		sample.create(16,40,16)
		for i in plan.cells:
			if plan.grade[i]<.76 or plan.heights[i]<4 or plan.heights[i]>23 or plan.distance[i]>70:
				continue
			var p := Plan.point(i)
			var origin := Vector3i(p.x*2.-8,0,p.y*2.-8)
			gen.generate_block(sample,origin,0)
			var gap := {}
			for z in 16:
				for x in 16:
					var bottom := -1
					for y in 40:
						if sample.get_voxel_f(x,y,z,VoxelBuffer.CHANNEL_SDF)<0.:
							if bottom>=0 and y-bottom>=5 and bottom>1:
								gap[Vector2i(x,z)] = bottom
								break
							bottom = -1
						elif bottom<0:
							bottom = y
			count += gap.size()
			for q: Vector2i in gap:
				var width := 0
				for z in range(-2,3):
					for x in range(-2,3):
						if abs(gap.get(q+Vector2i(x,z),-10)-gap[q])<=1:
							width += 1
				if width>widest:
					widest = width
					example = Vector3(origin+Vector3i(q.x,gap[q],q.y))*.5
		print("LENS ",value," columns ",count," contiguous ",widest," at ",example)
	quit()
