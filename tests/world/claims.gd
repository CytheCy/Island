extends SceneTree
## Differential check against the full general-purpose plan query.
const Distribution = preload("../../art/rocks/distribution.gd")

class FullQuery extends Distribution:
	func _site(p: Vector2) -> Dictionary:
		return plan.query(p)


func _initialize() -> void:
	var plan := preload("../../island/bedrock.gd").new()
	assert(plan.generate(158))
	var world := preload("../../production/world.gd").new()
	world.use_plan(plan,"Claims",plan.access.primary)
	var cells: Array[Vector2i] = []
	for index: int in plan.access.routes.Village.cells:
		var center := Distribution.address(plan.site_at(index))
		for z in range(-5,6):
			for x in range(-5,6):
				cells.append(center+Vector2i(x,z))
	for i in range(-250,251,5):
		cells.append(Vector2i(i,-i))
	var expected := {}
	for source: Distribution in [FullQuery.new(world),Distribution.new(world),Distribution.new(world),FullQuery.new(world)]:
		var start := Time.get_ticks_usec()
		for cell in cells:
			source.candidates(cell)
		var us := Time.get_ticks_usec()-start
		if expected.is_empty():
			expected = source.cache
		assert(expected==source.cache)
		print("CLAIMS control=",source is FullQuery," cells=",expected.size()," us=",us)
	quit()
