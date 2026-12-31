extends RefCounted
## Snapshot the existing access tree as a small weighted-by-distance graph.
var graph := AStar2D.new()
var ends := PackedInt32Array()
var origin := -1
var requests := 0
var steps := 0


func build(plan: RefCounted) -> void:
	for path: Dictionary in plan.access.routes.values():
		var previous := -1
		for cell: int in path.cells:
			if origin<0:
				origin = cell
			if not graph.has_point(cell):
				graph.add_point(cell,plan.point(cell))
			if previous>=0 and not graph.are_points_connected(previous,cell):
				graph.connect_points(previous,cell)
			previous = cell
		if previous>=0 and previous!=origin:
			ends.append(previous)
	assert(ends.size()>1)


func request() -> int:
	var goal := ends[requests%ends.size()]
	requests += 1
	var path := graph.get_id_path(origin,goal)
	steps += path.size()
	return path.size()
