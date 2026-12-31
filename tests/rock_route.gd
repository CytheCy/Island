extends RefCounted
## Two detours on the existing seed 158 route. The controller still owns
## gravity, stepping and landing. Distinguish an attempted jump from a hit.
var terrain: Node
var walker: CharacterBody3D
var phase := 0
var began := 0.
var start: float
var target := Vector3.ZERO
var heading := Vector3.ZERO
var landed := false
var ceiling := false
var edit := false
var previous := Vector3.ZERO


func _init(land: Node, at: float) -> void:
	terrain = land
	walker = land.player
	start = at


func _ray(point: Vector3, delta: Vector3, mask: int) -> Dictionary:
	return walker.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(point,point+delta,mask,[walker.get_rid()]))


func _move(p: Vector3) -> void:
	for action in ["north","sprint","jump"]:
		Input.action_release(action)
	terrain.pending_pose = [p,Vector3.ZERO,Vector3.ZERO]
	terrain.relocate(p)
	print("ROCK MOVE ",p)


func _aim() -> void:
	walker.rotation.y = atan2(-heading.x,-heading.z)


func _select() -> bool:
	for items: Dictionary in terrain.rocks.cells.values():
		for item: Dictionary in items.values():
			if item.owner<0 or item.length<.84 or item.length>3.8:
				continue
			target = item.pose.origin
			var hit := _ray(target+Vector3.UP*3.,Vector3.DOWN*5.,4)
			print("JUMP SITE ",target," ",item.length," ",hit.get("normal"))
			if not hit or hit.normal.y<.73:
				continue
			for i in 8:
				heading = Vector3.FORWARD.rotated(Vector3.UP,PI*.25*i)
				var ground := _ray(target-heading*1.97+Vector3.UP*3.,Vector3.DOWN*6.,5)
				if not ground or ground.normal.y<.85 or ground.collider==terrain.rocks.body:
					continue
				var rise: float = hit.position.y-ground.position.y
				if rise<.19 or rise>.87:
					continue
				print("ROCK TARGET ",item.id," ",target," ",rise)
				_move(ground.position+Vector3.UP*.09)
				return true
	return false


func step(t: float) -> bool:
	if t<start or phase==9:
		return false
	if terrain.get_parent().loading:
		return true
	var age := t-began
	match phase:
		0:
			_move(Vector3(-1174,14.6,-898.5))
			phase = 1
		1:
			previous = walker.position
			ceiling = not _ray(previous+Vector3.UP,Vector3.UP*5.,1).is_empty()
			heading = Vector3.FORWARD
			_aim()
			Input.action_press("north")
			began = t
			phase = 2
		2:
			if age>.52:
				print("ROOF ",ceiling," ",previous," to ",walker.position)
				Input.action_release("north")
				terrain.relocate(terrain.config.plan.info.cliff)
				phase = 3
		3:
			if terrain.rocks.todo:
				return true
			print("HEADLAND ",walker.position,terrain.rocks.metrics())
			phase = 4 if _select() else 8
		4:
			_aim()
			if walker.is_on_floor():
				began = t
				Input.action_press("jump")
				Input.action_press("north")
				phase = 5
		5:
			Input.action_release("jump")
			if age>.46:
				Input.action_release("north")
			if age>.5 and walker.is_on_floor():
				var hit := _ray(walker.position+Vector3.UP*.15,Vector3.DOWN*.4,4)
				landed = landed or not hit.is_empty()
			if age>1.15:
				print("ROCK JUMP landed ",landed," ",walker.position)
				walker.rotation.y += PI
				Input.action_press("north")
				began = t
				phase = 6
		6:
			if age>2.25:
				Input.action_release("north")
				edit = terrain.editor.apply("dig",target-Vector3.UP*.32,2.)
				print("ROCK DIG ",edit," us ",terrain.editor.cpu_us)
				phase = 7
				began = t
		7:
			if age>1.:
				if edit:
					print("ROCK UNDO ",terrain.editor.history())
				phase = 8
				began = t
		8:
			if age>1.:
				if edit:
					print("ROCK REDO ",terrain.editor.history(true))
				print("ROCK DETOUR END ",terrain.rocks.metrics())
				Input.action_press("north")
				phase = 9
	return true
