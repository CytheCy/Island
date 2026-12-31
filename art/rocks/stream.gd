extends Node3D
## Gameplay obstacles live on layer 3. Terrain-only rays and brush targets
## stay on layer 1. One static body holds a shape owner per nearby mass.
const Distribution = preload("distribution.gd")
const Library = preload("library.gd")
const Support = preload("../details/support.gd")
const RADIUS := 5
const PHYSICS := 20.
var terrain: Node
var sites: Distribution
var library: Library
var support: Support
var body := StaticBody3D.new()
var cells := {}
var todo: Array[Vector2i] = []
var center := Vector2i.MAX
var last := Vector3.INF
var quiet := 0
var dirty := {}
var integrated := 0
var collision_us := 0
var placement_us := 0
var peak_us := 0
var quality := 1
var settings := {"Range":36.,"Density":1.,"Geometry":2,"Shadows":1,"Palette":-1,
	"Collision":false,"Supports":false,"LOD":false}
var markers := MeshInstance3D.new()


func setup(land: Node, art: RefCounted) -> void:
	terrain = land
	quality = art.graphics_quality
	sites = Distribution.new(terrain.config)
	support = Support.new(land)
	library = Library.new(art)
	body.collision_layer = 4
	body.collision_mask = 0
	add_child(body)
	add_child(markers)
	land.editor.changed.connect(invalidate)


func invalidate(area: AABB) -> void:
	# Resample only claims touching the edit, retaining other shape owners.
	var rect := Rect2(Vector2(area.position.x,area.position.z),Vector2(area.size.x,area.size.z))
	for cell: Vector2i in cells:
		if not rect.grow(6.).intersects(Rect2(Vector2(cell)*8.,Vector2.ONE*8.)):
			continue
		var items: Dictionary = cells[cell]
		for item: Dictionary in items.values():
			if not rect.grow(item.length*.62+1.).has_point(item.p):
				continue
			# Ignore paint and distant work in the same column. If the
			# supports are unchanged keep the standing collider through remesh.
			var changed := false
			for q: Vector3 in item.contacts:
				if area.grow(item.length+.75).has_point(q) and (
						not _original(q) or not _thick(q,item.pose.basis.y.normalized(),item.length)):
					changed = true
					break
			if changed:
				_drop(item)
				items.erase(item.id)
		dirty[cell] = true
		_enqueue(cell)
	quiet = 5


func _drop(item: Dictionary) -> void:
	if item.owner>=0:
		body.remove_shape_owner(item.owner)
	item.node.free()


func _enqueue(cell: Vector2i) -> void:
	if not todo.has(cell):
		todo.append(cell)


func _schedule(next: Vector2i) -> void:
	var old := center
	center = next
	sites.trim(center,RADIUS)
	todo.clear()
	for cell: Vector2i in cells.keys():
		var delta := (cell-center).abs()
		if maxi(delta.x,delta.y)>RADIUS:
			for item: Dictionary in cells[cell].values():
				_drop(item)
			cells.erase(cell)
			dirty.erase(cell)
	for z in range(-RADIUS,RADIUS+1):
		for x in range(-RADIUS,RADIUS+1):
			var cell := center+Vector2i(x,z)
			# Retry the inner ring when previously unavailable LOD0 reaches it.
			if not cells.has(cell) or maxi(absi(x),absi(z))==2 or dirty.has(cell):
				_enqueue(cell)
	todo.sort_custom(func(a: Vector2i,b: Vector2i) -> bool:
		return a.distance_squared_to(center)<b.distance_squared_to(center))
	if old==Vector2i.MAX or old.distance_squared_to(center)>4:
		quiet = 4


func _hit(p: Vector3) -> Dictionary:
	support.ray.from = p+Vector3.UP*16.
	support.ray.to = p-Vector3.UP*16.
	return get_world_3d().direct_space_state.intersect_ray(support.ray)


func _original(p: Vector3) -> bool:
	# Compare only the small column at a measured contact. Whole 16^3
	# native blocks per foot are needlessly expensive during movement.
	var origin := Vector3i((p*2.).round())-Vector3i.UP
	var buffer := VoxelBuffer.new()
	buffer.create(1,3,1)
	terrain.volume.generator.generate_block(buffer,origin,0)
	for i in 3:
		var original := buffer.get_voxel_f(0,i,0,VoxelBuffer.CHANNEL_SDF)
		var current: float = terrain.brush.get_voxel_f(origin+Vector3i.UP*i)
		if (original<0.)!=(current<0.):
			return false
	return buffer.get_voxel_f(0,0,0,VoxelBuffer.CHANNEL_SDF)<0. and buffer.get_voxel_f(0,2,0,VoxelBuffer.CHANNEL_SDF)>=0.


func _thick(p: Vector3, normal: Vector3, length: float) -> bool:
	# A valid top contact may sit on a thin overhang. Trace the buried
	# envelope so neither a weak cap nor a tunnel can reveal its underside.
	var samples := ceili((length*.68+.25)*2.)
	for i in range(1,samples+1):
		for axis: Vector3 in [Vector3.UP,normal]:
			if terrain.brush.get_voxel_f(Vector3i((p*2.-axis*i).round()))>=0.:
				return false
	return true


func _contact(c: Dictionary) -> Dictionary:
	var hit := _hit(Vector3(c.p.x,c.height,c.p.y))
	if not hit or hit.normal.y<.74 or hit.position.y< -c.length*.34:
		return {}
	var floor_point: Vector3 = hit.position
	var normal: Vector3 = hit.normal
	var x := Vector3(cos(c.angle),0,sin(c.angle)).slide(normal).normalized()
	var basis := Basis(x,normal,x.cross(normal))
	var contacts := PackedVector3Array([floor_point])
	if not _original(floor_point) or not _thick(floor_point,normal,c.length):
		return {}
	var water: Dictionary = terrain.freshwater.sample(c.p)
	if water.body_id and water.water_surface-floor_point.y>c.length*.29:
		return {}
	for dir: Vector3 in [x,-x,basis.z,-basis.z]:
		var foot: Vector3 = floor_point+dir*c.length*(.33 if absf(dir.dot(x))>.5 else .24)
		var check := _hit(foot)
		if not check or check.normal.y<.54 or absf(check.position.y-foot.y)>.045+c.length*.09:
			return {}
		if c.length>=.8 and (not _original(check.position) or not _thick(check.position,normal,c.length)):
			return {}
		contacts.append(check.position)
	return {"pose":Transform3D(basis.scaled(Vector3.ONE*c.length),floor_point-normal*c.sink*c.length),
		"contacts":contacts}


func _build(cell: Vector2i) -> void:
	var recheck := dirty.erase(cell)
	if not cells.has(cell):
		cells[cell] = {}
	var items: Dictionary = cells[cell]
	for c: Dictionary in sites.candidates(cell):
		if (items.has(c.id) and not recheck) or not sites.clear_of_neighbors(cell,c):
			continue
		var placement := _contact(c)
		if not placement:
			if items.has(c.id):
				_drop(items[c.id])
				items.erase(c.id)
			continue
		# Even unchanged voxel signs can move an adjacent simplified
		# triangle by millimetres. Refresh both transforms in place.
		if items.has(c.id):
			var old: Dictionary = items[c.id]
			old.pose = placement.pose
			old.contacts = placement.contacts
			old.node.transform = placement.pose
			if old.owner>=0:
				body.shape_owner_set_transform(old.owner,placement.pose)
			continue
		var item := c.merged(placement)
		var node := MeshInstance3D.new()
		node.transform = placement.pose
		item.node = node
		item.owner = -1
		item.level = -1
		item.reach = minf(settings.Range,20.+c.length*6.)*(.89+.11*c.rank)
		node.material_override = library.appearance(c.key,Vector3(c.hard,c.moist,c.shore),item.reach,settings.Palette)
		add_child(node)
		items[c.id] = item
		integrated += 1
		_update(item,terrain.viewer.position)


func _update(item: Dictionary, p: Vector3) -> void:
	var node: MeshInstance3D = item.node
	var dist := node.position.distance_to(p)
	var physical: bool = item.length>=.68 and dist<PHYSICS
	if physical!=(item.owner>=0):
		var start := Time.get_ticks_usec()
		if physical:
			item.owner = body.create_shape_owner(node)
			body.shape_owner_set_transform(item.owner,node.transform)
			for shape: Shape3D in library.collision(item.key):
				body.shape_owner_add_shape(item.owner,shape)
		else:
			body.remove_shape_owner(item.owner)
			item.owner = -1
		collision_us += Time.get_ticks_usec()-start
	var limit: float = 8.+minf(item.length,5.)*1.8+item.rank*3.
	var level := 2 if dist<limit else (1 if dist<limit+11. else 0)
	level = mini(level,mini(settings.Geometry,quality+1))
	if item.level!=level:
		node.mesh = library.mesh(item.key,level)
		item.level = level
		var tint := Vector3.ZERO
		if settings.LOD:
			tint = [Vector3(.84,.26,.1),Vector3(.86,.75,.21),Vector3(.12,.72,.63)][level]
		node.material_override.set_shader_parameter("debug_color",tint)
	node.cast_shadow = 1 if settings.Shadows>0 and (settings.Shadows==2 or item.length>1.) else 0
	node.visible = dist<item.reach+1. and item.rank<=settings.Density


func _process(_delta: float) -> void:
	var p: Vector3 = terrain.viewer.position
	var next := Distribution.address(p)
	if next!=center:
		_schedule(next)
	elif last.is_finite() and absf(last.y-p.y)>18. and not quiet:
		for key in cells:
			dirty[key] = true
		_schedule(next)
		quiet = 4
		last = Vector3.INF
	if quiet>0:
		if terrain.counts()[2]==0:
			quiet -= 1
		return
	if p.distance_squared_to(last)>1.:
		last = p
		for items: Dictionary in cells.values():
			for item: Dictionary in items.values():
				_update(item,p)
		_debug()
	if not todo:
		return
	var start := Time.get_ticks_usec()
	for step in 4:
		_build(todo.pop_front())
		if todo.is_empty() or Time.get_ticks_usec()-start>900:
			break
	var elapsed := Time.get_ticks_usec()-start
	placement_us += elapsed
	peak_us = maxi(peak_us,elapsed)
	if todo.is_empty():
		_debug()


func ready_at(p: Vector3) -> bool:
	return quiet==0 and center==Distribution.address(p) and (not todo or todo.front().distance_squared_to(center)>4)


func tune(value: Variant, key: String) -> void:
	settings[key] = value
	for items: Dictionary in cells.values():
		for item: Dictionary in items.values():
			item.reach = minf(settings.Range,20.+item.length*6.)*(.89+.11*item.rank)
			item.node.material_override = library.appearance(item.key,Vector3(item.hard,item.moist,item.shore),item.reach,settings.Palette)
			item.level = -1
	last = Vector3.INF


func _debug() -> void:
	markers.mesh = null
	if not settings.Supports and not settings.Collision:
		return
	var lines := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.vertex_color_use_as_albedo = true
	var count := 0
	for items: Dictionary in cells.values():
		for item: Dictionary in items.values():
			if item.owner<0:
				continue
			if count==0:
				lines.surface_begin(Mesh.PRIMITIVE_LINES,material)
			count += 1
			if settings.Supports:
				lines.surface_set_color(Color.GREEN)
				for q: Vector3 in item.contacts:
					lines.surface_add_vertex(q)
					lines.surface_add_vertex(q+Vector3.UP*.25)
			if settings.Collision:
				lines.surface_set_color(Color.ORANGE)
				for shape: Shape3D in library.collision(item.key):
					var faces := shape.get_debug_mesh().surface_get_arrays(0)
					for v: Vector3 in faces[Mesh.ARRAY_VERTEX]:
						lines.surface_add_vertex(item.pose*v)
	if count:
		lines.surface_end()
		markers.mesh = lines


func metrics() -> String:
	var count := 0
	for items: Dictionary in cells.values():
		count += items.size()
	return "\nRocks %d   owners %d   placed %d   placement %.2f ms (peak %.2f)   collision %.2f ms"%[
		count,body.get_shape_owners().size(),integrated,placement_us*.001,peak_us*.001,collision_us*.001]
